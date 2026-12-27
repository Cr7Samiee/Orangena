#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-3.0-or-later
# Copyright (C) 2026 Orangena Project

"""
Orangena Developer Environment Manager Backend
Manages podman/toolbox containers for isolated development
"""

import subprocess
import json
import os
from PyQt6.QtCore import QObject, pyqtSlot, pyqtSignal

class DevEnvBackend(QObject):
    """Backend for development environment management"""
    
    statusChanged = pyqtSignal(str, str)  # (level, message)
    
    def __init__(self):
        super().__init__()
        self._check_podman()
    
    def _check_podman(self):
        """Check if podman is available"""
        try:
            subprocess.run(['podman', '--version'], capture_output=True, timeout=5)
        except FileNotFoundError:
            self.statusChanged.emit('warning', 'Podman not installed')
    
    @pyqtSlot(result=str)
    def listEnvironments(self):
        """List existing development containers"""
        try:
            result = subprocess.run(
                ['podman', 'ps', '-a', '--format', 'json'],
                capture_output=True,
                text=True,
                timeout=10
            )
            
            if result.returncode != 0:
                return '[]'
            
            containers = json.loads(result.stdout) if result.stdout.strip() else []
            
            envs = []
            for c in containers:
                envs.append({
                    'name': c.get('Names', ['unnamed'])[0] if isinstance(c.get('Names'), list) else c.get('Names', 'unnamed'),
                    'image': c.get('Image', 'unknown'),
                    'status': c.get('State', 'unknown'),
                    'id': c.get('Id', '')[:12]
                })
            
            return json.dumps(envs)
        except Exception as e:
            self.statusChanged.emit('error', f'Failed to list containers: {str(e)}')
            return '[]'
    
    @pyqtSlot(result=str)
    def listTemplates(self):
        """List available environment templates"""
        templates = [
            {
                'id': 'nodejs',
                'name': 'Node.js',
                'version': '20 LTS',
                'description': 'Node.js runtime with npm/yarn',
                'icon': '🟢'
            },
            {
                'id': 'python',
                'name': 'Python',
                'version': '3.12',
                'description': 'Python interpreter with pip',
                'icon': '🐍'
            },
            {
                'id': 'rust',
                'name': 'Rust',
                'version': '1.75',
                'description': 'Rust toolchain with cargo',
                'icon': '🦀'
            },
            {
                'id': 'go',
                'name': 'Go',
                'version': '1.21',
                'description': 'Go programming language',
                'icon': '🔷'
            },
            {
                'id': 'java',
                'name': 'Java',
                'version': 'OpenJDK 21',
                'description': 'Java Development Kit',
                'icon': '☕'
            },
            {
                'id': 'archlinux',
                'name': 'Arch Linux',
                'version': 'latest',
                'description': 'Full Arch environment',
                'icon': '🔵'
            }
        ]
        return json.dumps(templates)
    
    @pyqtSlot(str, str, str, result=bool)
    def createEnvironment(self, template_id, name, project_path):
        """Create new development environment"""
        try:
            image_map = {
                'nodejs': 'docker.io/library/node:20-alpine',
                'python': 'docker.io/library/python:3.12-slim',
                'rust': 'docker.io/library/rust:1.75-slim',
                'go': 'docker.io/library/golang:1.21-alpine',
                'java': 'docker.io/library/openjdk:21-slim',
                'archlinux': 'docker.io/library/archlinux:latest'
            }
            
            image = image_map.get(template_id, 'docker.io/library/alpine:latest')
            
            # Pull image first
            self.statusChanged.emit('info', f'Pulling image: {image}')
            pull_result = subprocess.run(
                ['podman', 'pull', image],
                capture_output=True,
                text=True,
                timeout=300
            )
            
            if pull_result.returncode != 0:
                self.statusChanged.emit('error', f'Failed to pull image: {pull_result.stderr}')
                return False
            
            # Create container (not running yet)
            self.statusChanged.emit('info', f'Creating container: {name}')
            create_result = subprocess.run(
                ['podman', 'create',
                 '--name', name,
                 '-v', f'{project_path}:/workspace:Z',
                 '-w', '/workspace',
                 '-it',
                 image,
                 '/bin/sh'],
                capture_output=True,
                text=True,
                timeout=30
            )
            
            if create_result.returncode == 0:
                self.statusChanged.emit('success', f'Environment "{name}" created')
                return True
            else:
                self.statusChanged.emit('error', f'Create failed: {create_result.stderr}')
                return False
        except Exception as e:
            self.statusChanged.emit('error', f'Error: {str(e)}')
            return False
    
    @pyqtSlot(str, result=bool)
    def startEnvironment(self, name):
        """Start an environment container"""
        try:
            result = subprocess.run(
                ['podman', 'start', name],
                capture_output=True,
                text=True,
                timeout=30
            )
            
            if result.returncode == 0:
                self.statusChanged.emit('success', f'Started: {name}')
                return True
            else:
                self.statusChanged.emit('error', f'Start failed: {result.stderr}')
                return False
        except Exception as e:
            self.statusChanged.emit('error', f'Error: {str(e)}')
            return False
    
    @pyqtSlot(str, result=bool)
    def stopEnvironment(self, name):
        """Stop an environment container"""
        try:
            result = subprocess.run(
                ['podman', 'stop', name],
                capture_output=True,
                text=True,
                timeout=30
            )
            
            if result.returncode == 0:
                self.statusChanged.emit('success', f'Stopped: {name}')
                return True
            else:
                self.statusChanged.emit('error', f'Stop failed: {result.stderr}')
                return False
        except Exception as e:
            self.statusChanged.emit('error', f'Error: {str(e)}')
            return False
    
    @pyqtSlot(str, result=bool)
    def deleteEnvironment(self, name):
        """Delete an environment container"""
        try:
            result = subprocess.run(
                ['podman', 'rm', '-f', name],
                capture_output=True,
                text=True,
                timeout=30
            )
            
            if result.returncode == 0:
                self.statusChanged.emit('success', f'Deleted: {name}')
                return True
            else:
                self.statusChanged.emit('error', f'Delete failed: {result.stderr}')
                return False
        except Exception as e:
            self.statusChanged.emit('error', f'Error: {str(e)}')
            return False
    
    @pyqtSlot(str, result=str)
    def getEnvironmentCommand(self, name):
        """Get the command to enter an environment via terminal"""
        return f"podman exec -it {name} /bin/sh"


if __name__ == '__main__':
    backend = DevEnvBackend()
    print("Templates:", backend.listTemplates())
    print("Environments:", backend.listEnvironments())
