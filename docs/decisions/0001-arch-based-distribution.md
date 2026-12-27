# ADR 0001: Build Orangena as an Arch-based x86-64 distribution

- **Status:** Accepted
- **Date:** 2026-12-27
- **Supersedes:** None

## Context

Orangena needs a modern package base, a reliable build system for bootable images, and a desktop environment that can be customised without maintaining an entire operating-system stack. The project should be distinctive through its desktop experience, original applications, and privacy-first design — not by rewriting core plumbing.

Official Arch Linux tooling covers most of this: Archiso builds live media, pacman manages packages, and Arch repositories supply the base system. Official Arch packages target x86-64.

## Decision

1. Build Orangena as an independent downstream distribution based on official Arch Linux x86-64 packages and tooling.
2. Use Archiso for live/install media and pacman/libalpm for package management.
3. Keep custom software in a separate signed `[orangena]` repository rather than replacing core Arch components.
4. Use KDE Plasma 6 as the desktop foundation and customise it through themes, QML Plasmoids, configuration, and original applications.
5. Fork an upstream component only when a specific, maintainable patch cannot be contributed upstream.
6. Treat ARM and other architectures as separate future tracks, not part of the initial target.

## Consequences

- The project benefits from Arch security updates and packaging work.
- Rolling-release changes in Arch can break Orangena packages, so a testing repository and regular rebuild/upgrade validation are required.
- Orangena must maintain its own branding, package signing, ISO build pipeline, and upstream attribution.
- The product must be described as “based on Arch Linux,” must not imply Arch endorsement, and must not use Arch trademarks as its own identity.
