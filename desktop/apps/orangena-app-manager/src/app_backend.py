#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-3.0-or-later
# Copyright (C) 2026 Orangena Project

"""
Orangena App Manager Backend
Integrates with pacman, snapper, and polkit for safe package management
"""

import subprocess
import json
import sys
from PyQt6.QtCore import QObject, pyqtSlot, pyqtSignal, pyqtProperty

class AppManagerBackend(QObject):
    """Backend for Orangena App Manager with pacman/snapper integration"""
    
    packagesChanged = pyqtSignal()
    statusChanged = pyqtSignal(str, str)  # (level, message)
    
    def __init__(self):
        super().__init__()
        self._packages = []
        self._updates_available = 0
    
    @pyqtSlot(str, result=str)
    def searchPackages(self, query):
        """Search for packages using pacman"""
        try:
            result = subprocess.run(
                ['pacman', '-Ss', query],
                capture_output=True,
                text=True,
                timeout=10
            )
            
            packages = []
            lines = result.stdout.strip().split('\n')
            
            i = 0
            while i < len(lines):
                if lines[i].startswith(' '):
                    i += 1
                    continue
                    
                # Format: repo/name version [installed]
                parts = lines[i].split()
                if len(parts) >= 2:
                    repo_name = parts[0]
                    version = parts[1] if len(parts) > 1 else ''
                    installed = '[installed]' in lines[i]
                    
                    # Description on next line
                    desc = lines[i+1].strip() if i+1 < len(lines) else ''
                    
                    packages.append({
                        'name': repo_name,
                        'version': version,
                        'installed': installed,
                        'description': desc
                    })
                i += 2
            
            return json.dumps(packages[:50])  # Limit to 50 results
        except Exception as e:
            self.statusChanged.emit('error', f'Search failed: {str(e)}')
            return '[]'
    
    @pyqtSlot(result=str)
    def listInstalled(self):
        """List installed packages"""
        try:
            result = subprocess.run(
                ['pacman', '-Q'],
                capture_output=True,
                text=True,
                timeout=10
            )
            
            packages = []
            for line in result.stdout.strip().split('\n'):
                parts = line.split()
                if len(parts) == 2:
                    packages.append({
                        'name': parts[0],
                        'version': parts[1],
                        'installed': True
                    })
            
            return json.dumps(packages)
        except Exception as e:
            self.statusChanged.emit('error', f'Failed to list packages: {str(e)}')
            return '[]'
    
    @pyqtSlot(result=int)
    def checkUpdates(self):
        """Check for available updates (non-privileged)"""
        try:
            result = subprocess.run(
                ['pacman', '-Qu'],
                capture_output=True,
                text=True,
                timeout=30
            )
            
            count = len([line for line in result.stdout.strip().split('\n') if line])
            self._updates_available = count
            return count
        except Exception as e:
            self.statusChanged.emit('warning', f'Update check failed: {str(e)}')
            return 0
    
    @pyqtSlot(str, result=bool)
    def createSnapshot(self, description):
        """Create pre-transaction snapshot via polkit"""
        try:
            result = subprocess.run(
                ['pkexec', 'snapper', '--no-dbus', '-c', 'root', 'create',
                 '--description', description, '--cleanup-algorithm', 'number'],
                capture_output=True,
                text=True,
                timeout=30
            )
            
            if result.returncode == 0:
                self.statusChanged.emit('success', f'Snapshot created: {description}')
                return True
            else:
                self.statusChanged.emit('error', f'Snapshot failed: {result.stderr}')
                return False
        except Exception as e:
            self.statusChanged.emit('error', f'Snapshot error: {str(e)}')
            return False
    
    @pyqtSlot(str, result=bool)
    def installPackage(self, package_name):
        """Install package via polkit-authenticated pacman"""
        try:
            # Create pre-install snapshot
            if not self.createSnapshot(f'pre-install-{package_name}'):
                return False
            
            result = subprocess.run(
                ['pkexec', 'pacman', '-S', '--noconfirm', package_name],
                capture_output=True,
                text=True,
                timeout=300
            )
            
            if result.returncode == 0:
                self.statusChanged.emit('success', f'Installed: {package_name}')
                return True
            else:
                self.statusChanged.emit('error', f'Install failed: {result.stderr}')
                return False
        except Exception as e:
            self.statusChanged.emit('error', f'Install error: {str(e)}')
            return False
    
    @pyqtSlot(str, result=bool)
    def removePackage(self, package_name):
        """Remove package via polkit-authenticated pacman"""
        try:
            # Create pre-remove snapshot
            if not self.createSnapshot(f'pre-remove-{package_name}'):
                return False
            
            result = subprocess.run(
                ['pkexec', 'pacman', '-R', '--noconfirm', package_name],
                capture_output=True,
                text=True,
                timeout=300
            )
            
            if result.returncode == 0:
                self.statusChanged.emit('success', f'Removed: {package_name}')
                return True
            else:
                self.statusChanged.emit('error', f'Remove failed: {result.stderr}')
                return False
        except Exception as e:
            self.statusChanged.emit('error', f'Remove error: {str(e)}')
            return False
    
    @pyqtSlot(result=bool)
    def updateSystem(self):
        """Update all packages via polkit-authenticated pacman"""
        try:
            # Create pre-update snapshot
            if not self.createSnapshot('pre-system-update'):
                return False
            
            result = subprocess.run(
                ['pkexec', 'pacman', '-Syu', '--noconfirm'],
                capture_output=True,
                text=True,
                timeout=600
            )
            
            if result.returncode == 0:
                self.statusChanged.emit('success', 'System updated successfully')
                self._updates_available = 0
                return True
            else:
                self.statusChanged.emit('error', f'Update failed: {result.stderr}')
                return False
        except Exception as e:
            self.statusChanged.emit('error', f'Update error: {str(e)}')
            return False


if __name__ == '__main__':
    # CLI test mode
    backend = AppManagerBackend()
    print("Testing App Manager Backend...")
    print(f"Updates available: {backend.checkUpdates()}")
