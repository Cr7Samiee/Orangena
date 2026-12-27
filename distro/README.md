# Distribution

Everything required to build the Orangena live image, install it, and maintain its packages lives here.

| Path | Purpose | Status |
|---|---|---|
| [`archiso/`](archiso/) | Custom Archiso profile (live environment, boot configuration, packages list) | Empty — Phase 2 |
| [`installer/`](installer/) | Graphical installer configuration and shared post-install setup | Empty — Phase 2 |
| [`packages/`](packages/) | Arch package recipes for branding, system configuration, and applications | Empty — Phase 2 |
| [`repo/`](repo/) | Repository configuration, signing policy, and promotion rules | Empty — Phase 2 |
| [`config/`](config/) | System configuration files delivered to installed systems | Empty — Phase 2 |

## Rules

1. **No installed-system files in `airootfs`.** Only live-media requirements belong in the Archiso overlay; everything needed after installation must come from packages or installer configuration.
2. **Upstream first.** Do not shadow an Arch package without an ADR or documented reason.
3. **Clean builds.** Packages are built in a clean Arch chroot inside the `orangena-builder` VM, never against the host's package state.
4. **No secrets or build output in Git.** ISOs, package tarballs, repository databases, and signing keys are ignored and must stay outside the repository.
5. **Pinned media builds.** Each ISO records the exact package versions used. Installed systems continue to receive rolling updates.

See [the architecture](../docs/architecture.md) for the build flow and package policy.
