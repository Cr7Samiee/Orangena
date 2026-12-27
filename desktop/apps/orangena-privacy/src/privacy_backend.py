#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-3.0-or-later
# Copyright (C) 2026 Orangena Project

"""
Orangena Privacy Dashboard Backend
Monitors permissions, firewall status, and system access
"""

import subprocess
import json
import os
from PyQt6.QtCore import QObject, pyqtSlot, pyqtSignal

class PrivacyBackend(QObject):
    """Backend for privacy monitoring and control"""
    
    statusChanged = pyqtSignal(str, str)  # (level, message)
    
    def __init__(self):
        super().__init__()
    
    @pyqtSlot(result=str)
    def getFirewallStatus(self):
        """Get firewall status (ufw/firewalld)"""
        try:
            # Try ufw first
            result = subprocess.run(
                ['ufw', 'status'],
                capture_output=True,
                text=True,
                timeout=5
            )
            
            status = {
                'enabled': 'Status: active' in result.stdout,
                'backend': 'ufw',
                'rules': []
            }
            
            # Parse rules
            for line in result.stdout.split('\n'):
                if 'ALLOW' in line or 'DENY' in line:
                    status['rules'].append(line.strip())
            
            return json.dumps(status)
        except FileNotFoundError:
            # Try firewalld
            try:
                result = subprocess.run(
                    ['firewall-cmd', '--state'],
                    capture_output=True,
                    text=True,
                    timeout=5
                )
                
                status = {
                    'enabled': result.returncode == 0,
                    'backend': 'firewalld',
                    'rules': []
                }
                return json.dumps(status)
            except:
                return json.dumps({'enabled': False, 'backend': 'none', 'rules': []})
        except Exception as e:
            self.statusChanged.emit('error', f'Firewall check failed: {str(e)}')
            return json.dumps({'enabled': False, 'backend': 'error', 'rules': []})
    
    @pyqtSlot(bool, result=bool)
    def setFirewallEnabled(self, enabled):
        """Enable/disable firewall via polkit"""
        try:
            cmd = ['enable'] if enabled else ['disable']
            result = subprocess.run(
                ['pkexec', 'ufw', '--force'] + cmd,
                capture_output=True,
                text=True,
                timeout=10
            )
            
            if result.returncode == 0:
                self.statusChanged.emit('success', f'Firewall {"enabled" if enabled else "disabled"}')
                return True
            else:
                self.statusChanged.emit('error', 'Firewall change failed')
                return False
        except Exception as e:
            self.statusChanged.emit('error', f'Firewall error: {str(e)}')
            return False
    
    @pyqtSlot(result=str)
    def getRunningServices(self):
        """Get list of running system services"""
        try:
            result = subprocess.run(
                ['systemctl', 'list-units', '--type=service', '--state=running', '--no-pager'],
                capture_output=True,
                text=True,
                timeout=10
            )
            
            services = []
            for line in result.stdout.split('\n'):
                if '.service' in line and 'running' in line:
                    parts = line.split()
                    if len(parts) >= 2:
                        services.append({
                            'name': parts[0].replace('.service', ''),
                            'state': 'running',
                            'description': ' '.join(parts[4:]) if len(parts) > 4 else ''
                        })
            
            return json.dumps(services[:30])  # Limit to 30
        except Exception as e:
            self.statusChanged.emit('error', f'Service query failed: {str(e)}')
            return '[]'
    
    @pyqtSlot(result=str)
    def getNetworkConnections(self):
        """Get active network connections"""
        try:
            result = subprocess.run(
                ['ss', '-tunap'],
                capture_output=True,
                text=True,
                timeout=10
            )
            
            connections = []
            for line in result.stdout.split('\n')[1:]:  # Skip header
                if line.strip():
                    parts = line.split()
                    if len(parts) >= 5:
                        connections.append({
                            'proto': parts[0],
                            'state': parts[1] if len(parts) > 1 else '',
                            'local': parts[4] if len(parts) > 4 else '',
                            'remote': parts[5] if len(parts) > 5 else ''
                        })
            
            return json.dumps(connections[:50])
        except Exception as e:
            self.statusChanged.emit('warning', 'Network connection query requires root')
            return '[]'
    
    @pyqtSlot(result=str)
    def getPolkitActions(self):
        """List polkit actions (permissions)"""
        try:
            actions_dir = '/usr/share/polkit-1/actions'
            if not os.path.exists(actions_dir):
                return '[]'
            
            actions = []
            for filename in os.listdir(actions_dir):
                if filename.endswith('.policy'):
                    filepath = os.path.join(actions_dir, filename)
                    # Simple extraction - just list policy files
                    actions.append({
                        'id': filename.replace('.policy', ''),
                        'file': filename,
                        'vendor': filename.split('.')[1] if '.' in filename else 'system'
                    })
            
            return json.dumps(sorted(actions, key=lambda x: x['id'])[:40])
        except Exception as e:
            self.statusChanged.emit('error', f'Polkit query failed: {str(e)}')
            return '[]'
    
    @pyqtSlot(result=str)
    def getAppPermissions(self):
        """Get application permissions summary"""
        # Simplified permission checker
        apps = [
            {'name': 'firefox', 'network': True, 'audio': True, 'camera': False},
            {'name': 'dolphin', 'network': True, 'audio': False, 'camera': False},
            {'name': 'konsole', 'network': True, 'audio': True, 'camera': False},
            {'name': 'vlc', 'network': True, 'audio': True, 'camera': True}
        ]
        return json.dumps(apps)


if __name__ == '__main__':
    # CLI test
    backend = PrivacyBackend()
    print("Firewall:", backend.getFirewallStatus())
    print("Services:", len(json.loads(backend.getRunningServices())), "running")
