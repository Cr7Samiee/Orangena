# Tests

Orangena uses a small test pyramid. Early work is validated manually in VirtualBox; automated tests are added alongside the code they cover.

| Directory | Scope |
|---|---|
| [`unit/`](unit/) | Fast tests for application logic, parsers, permission rules, and package helpers |
| [`integration/`](integration/) | Cross-component tests inside a VM, such as package transactions, snapshots, and D-Bus/polkit policies |
| [`virtualbox/`](virtualbox/) | Boot, installation, update, rollback, and fallback acceptance cases |

## Rules

- Every test that changes disks, bootloaders, kernels, or packages runs inside a VirtualBox VM.
- Tests never touch the Windows host, physical disks, or the host boot configuration.
- Tests that require special privileges must use a disposable VM snapshot and document how to restore it.
- A test result is not a support claim: report the VM configuration, image version, and exact steps.
- AI features are tested both with no model installed and with a model that is allowed to propose actions. Proposed actions must never execute without confirmation.

Start with the [VirtualBox acceptance plan](virtualbox/README.md).
