# ADR 0002: Validate initial builds only in VirtualBox

- **Status:** Accepted
- **Date:** 2026-12-27
- **Supersedes:** None

## Context

The development machine is a daily-driver laptop running Windows and WSL2. Early distribution work involves partitioning disks, installing bootloaders, replacing kernels, and testing recovery paths. Doing this on physical hardware before the image is stable risks data loss, boot failures, and changes to the host firmware or existing operating system.

VirtualBox 7.2.14 is already installed on the host and can safely contain both the build environment and the test system.

## Decision

1. All Phase 1 and Phase 2 builds and tests run inside VirtualBox virtual machines.
2. Use two VMs, run one at a time:
   - `orangena-builder`: Arch Linux, 4 vCPU, 6 GB RAM, 50 GB disk, NAT.
   - `orangena-test`: UEFI, 4 vCPU, 6 GB RAM, 50 GB disk, VMSVGA, 128 MB VRAM, 3D acceleration enabled, NAT.
3. The initial guest target is x86-64 with UEFI firmware.
4. Do not use physical disk passthrough, raw disks, host USB boot, bridged networking, or dual-boot configuration during this phase.
5. Do not modify the Windows host, its firmware settings, or its boot configuration.
6. Physical-hardware validation requires a separate, later decision and an explicit test plan.

## Consequences

- Early mistakes are contained in virtual disks and can be discarded with a VM snapshot.
- No claims can be made about real Wi-Fi, Bluetooth, GPU, audio, Secure Boot, or laptop hardware support.
- VirtualBox graphics may not represent real GPU performance, so the design must include an opaque/software-rendering fallback.
- The build environment is slower than a native Arch installation but remains reproducible and isolated.
- The architecture and tests must not depend on VirtualBox-specific devices beyond what is needed to run the test VM.
