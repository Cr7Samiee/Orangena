# Contributing to Orangena

Orangena is at an early stage. Small, well-documented changes are more useful than large speculative ones.

## Scope guardrails

Until the roadmap says otherwise:

- Do not modify the development host's operating system, bootloader, or physical disks.
- Build and test only inside VirtualBox virtual machines.
- Do not claim support for physical hardware, Secure Boot, ARM, or GPU acceleration.
- Do not add telemetry, hidden network calls, or default cloud AI providers.
- Do not add a generic privileged command endpoint for applications or the AI assistant.
- Do not fork an Arch or KDE component unless a maintainable patch is clearly necessary.
- Do not commit signing keys, passwords, tokens, or proprietary model files.
- Keep installed-system configuration in packages, not Archiso `airootfs/` overlays.

## Where does a change belong?

| Change | Location |
|---|---|
| Architecture or design decision | `docs/decisions/` |
| Roadmap or documentation | `docs/` |
| Archiso live profile | `distro/archiso/` |
| Installer configuration | `distro/installer/` |
| Package recipe | `distro/packages/` |
| Repository policy or signing configuration | `distro/repo/` |
| System configuration for installed systems | `distro/config/` |
| Plasma theme or SDDM theme | `desktop/theme/`, `desktop/sddm/` |
| Widgets and panel layouts | `desktop/plasmoids/` |
| Original application | `desktop/apps/<app-name>/` |
| Build or VM automation | `scripts/` |
| Tests and acceptance cases | `tests/` |
| Final logo and brand assets | `branding/logo/` |

## Making a change

1. Read the relevant documents in `docs/`.
2. Open or reference an issue for anything larger than a typo or small doc fix.
3. Create a focused branch.
4. Make the smallest change that solves the problem.
5. Update docs and tests in the same change when behaviour changes.
6. Run the checks listed in the pull request template or description.

Suggested commit prefixes:

```text
docs: add storage layout decision
feat(desktop): add weather plasmoid
fix(assistant): require confirmation before snapshot restore
build(archiso): pin package snapshot
test(virtualbox): add upgrade smoke test
```

## Architecture decisions

Record a decision when it is expensive to reverse or affects security, packaging, or the user experience. Copy the ADR format from `docs/decisions/README.md`. Use status `Proposed` until reviewed; do not rewrite accepted ADRs — add a new one that supersedes them.

## Testing expectations

- **Documentation and branding:** check links, spelling, and consistency with the architecture.
- **Shell/automation:** run ShellCheck and the relevant tests.
- **Packages:** build in a clean chroot; do not rely on host packages.
- **Desktop and applications:** run unit tests and the relevant VirtualBox acceptance cases.
- **Security-sensitive changes:** describe the threat, permissions required, and how the action is cancelled or rolled back.

Because the project is pre-alpha, manual verification notes in the pull request are acceptable when automated tests do not exist yet. State exactly what was tested and what was not.

## Reporting bugs and security issues

- Open a normal issue for documentation, packaging, or UI problems.
- For a security vulnerability, do not publish exploit details in a public issue. Contact the maintainer privately through the GitHub profile linked from the repository until a security policy is published.

## Review checklist

- [ ] Fits the current roadmap and scope
- [ ] Does not modify real hardware or host configuration
- [ ] Follows the privilege model
- [ ] Keeps AI actions confirmable and auditable
- [ ] Includes or updates tests and documentation
- [ ] Does not introduce unlicensed assets or unverified model files
- [ ] Keeps upstream compatibility and attribution intact
