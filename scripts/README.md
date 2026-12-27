# Scripts

Automation for building and testing Orangena lives here. No executable scripts exist yet; they are added as each phase needs them.

## Planned scripts

| Script area | Responsibility |
|---|---|
| `build-packages.*` | Build package recipes in a clean Arch chroot inside `orangena-builder` |
| `make-repo.*` | Generate repository databases, sign metadata, and promote packages from testing to stable |
| `build-iso.*` | Run Archiso against `distro/archiso/` using a pinned package snapshot and emit checksums/manifests |
| `vm-*.ps1` / `vm-*.sh` | Create, start, snapshot, and inspect the VirtualBox builder/test VMs via `VBoxManage` |
| `verify-iso.*` | Check signatures, checksums, manifest completeness, and required files |

## Rules

- Scripts must fail loudly and never silently fall back to unsigned or unpinned inputs.
- No signing keys, passwords, API tokens, or personal paths are committed.
- Build scripts target the Arch builder VM, not the Windows or WSL host.
- VM automation may create or control VirtualBox VMs but must not touch physical disks, host boot settings, or bridged networking.
- Use `set -euo pipefail` in Bash scripts and `$ErrorActionPreference = 'Stop'` in PowerShell scripts.
- Destructive operations must require an explicit flag and confirm the target before running.
