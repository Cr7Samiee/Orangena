# Orangena Roadmap

This roadmap turns the architecture into small, testable milestones. Dates are intentionally omitted; a phase is complete only when its exit criteria are met.

**Current phase:** Phase 1 — Research and VirtualBox build environment
**Current release target:** 0.1 technical preview (VirtualBox only)

## Phase 0 — Foundation

- [x] Write the initial architecture report
- [x] Choose the working distribution name **Orangena**
- [x] Record the Arch-based and VirtualBox-first decisions as ADRs
- [x] Create the repository structure and documentation index
- [x] Add selected logo concepts and UI mockup references to `branding/reference/`
- [ ] Finalize the project license
- [ ] Prepare the final `Orangena` vector logo and wordmark

**Exit criteria:** The project direction is documented and the repository has a clear, navigable structure.

## Phase 1 — Research and VirtualBox build environment

- [x] Create the `orangena-builder` VirtualBox VM (4 vCPU, 6 GB RAM, 50 GB disk, NAT)
- [x] Install Arch Linux inside `orangena-builder`
- [x] Verify the Archiso build dependencies inside the builder VM
- [x] Build an unmodified Archiso image
- [x] Create the `orangena-test` VirtualBox VM (UEFI, 4 vCPU, 6 GB RAM, 50 GB disk, VMSVGA, 3D acceleration on, NAT)
- [x] Boot the unmodified Archiso image in `orangena-test` in UEFI mode
- [x] Record exact VirtualBox, Archiso, and guest package versions
- [ ] Decide the graphical installer foundation after a short Calamares spike
- [ ] Confirm the default Btrfs/Snapper/boot layout can snapshot and roll back inside VirtualBox

**Exit criteria:** An unmodified Archiso image builds in the builder VM, boots in the test VM, and the storage/rollback design has been demonstrated. No physical hardware is touched.

## Phase 2 — First Orangena ISO and installer

- [ ] Create the `orangena-keyring` package
- [ ] Create the `[orangena]` and `[orangena-testing]` repository structure and signing process
- [ ] Package the branding, Plasma customisation, and base system configuration
- [ ] Create the custom Archiso profile in `distro/archiso/`
- [ ] Boot the branded live environment in VirtualBox
- [ ] Configure the installer with the shared package list and post-install module
- [ ] Install Orangena to a VirtualBox virtual disk
- [ ] Boot the installed system after removing the ISO
- [ ] Test a package update and a snapshot rollback
- [ ] Produce signed, checksummed, manifest-backed 0.1 preview media

**Exit criteria:** All VirtualBox acceptance tests for 0.1 pass. Release is labelled a technical preview and claims no real-hardware support.

## Phase 3 — Desktop customisation

- [ ] Build the global Plasma theme: colours, icons, cursors, decorations, splash, wallpapers
- [ ] Theme SDDM with the white orbital O on dark charcoal
- [ ] Create the QML design-token library
- [ ] Build the floating panel/dock layout and window rules
- [ ] Build widgets: weather, calendar, notes/reminders, file shortcuts, media controls
- [ ] Verify readability and keyboard navigation at common resolutions
- [ ] Verify the opaque/software-rendering fallback in VirtualBox
- [ ] Check contrast, reduced-motion, and reduced-transparency behaviour

**Exit criteria:** The desktop is visually consistent, usable without glass effects, and passes acceptance tests in VirtualBox.

## Phase 4 — Original applications

Build shared infrastructure first, then release applications one at a time.

- [ ] Create the shared QML component library and design-token package
- [ ] Create the small privileged broker with named polkit actions and audit logging
- [ ] **System Recovery Center** — snapshot list, pre-update snapshot, rollback, clear warnings
- [ ] **Smart Application Manager** — package search, plan, apply, snapshot, Flatpak support if enabled
- [ ] **Privacy Dashboard** — permission views and changes through existing subsystems
- [ ] **Developer Environment Manager** — project containers and user-level toolchains
- [ ] **ML System Monitor** — metrics collector and local dashboard (ML layer in Phase 6)
- [ ] **Orangena AI Assistant** — UI shell and policy model (AI integration in Phase 5)

**Exit criteria:** Each application is packaged, has unit tests, follows the permission model, and passes its VirtualBox smoke test.

## Phase 5 — AI integration

- [ ] Add optional Ollama packaging/configuration and local model management
- [ ] Define typed tools for a small set of allowlisted actions
- [ ] Implement preview, explicit confirmation, and audit logging
- [ ] Add prompt redaction and content-trust boundaries
- [ ] Add optional, clearly labelled cloud provider configuration
- [ ] Test with no model installed, a small local model, and a cloud provider disabled

**Exit criteria:** The assistant works offline when a model is present, never changes system state without confirmation, and sends no data by default.

## Phase 6 — ML-powered monitoring

- [ ] Define metric collection and retention limits
- [ ] Build local baselines and an offline scikit-learn training pipeline
- [ ] Package a versioned inference artifact for the Rust monitor
- [ ] Add explainable anomaly signals and baseline reset
- [ ] Verify the monitor never performs automatic corrective actions
- [ ] Test with synthetic load and bounded disk usage in VirtualBox

**Exit criteria:** Anomaly alerts are explainable, storage use is bounded, and the ML layer can be disabled without breaking basic monitoring.

## Phase 7 — Hardening and expanded testing

- [ ] Add upgrade tests from the previous preview to the current build
- [ ] Add adversarial tests for the privileged broker and AI tool layer
- [ ] Add repository signing and key-rotation tests
- [ ] Expand VirtualBox coverage: low-RAM, no-3D-acceleration, 4K display, and multi-monitor
- [ ] Review package licenses and produce an SBOM
- [ ] Conduct an accessibility and keyboard-only review
- [ ] Define the conditions under which physical-hardware testing will be allowed
- [ ] Perform a security review of custom services and the AI tool boundary

**Exit criteria:** Known high-severity issues are resolved, recovery and update paths are tested, and hardware testing has an approved plan.

## Phase 8 — Public release

- [ ] Finalize the project license and trademark check for the Orangena name
- [ ] Publish vector brand assets and a contributor guide
- [ ] Finalize release channels and support policy
- [ ] Publish signed ISO, checksums, build manifest, and SBOM
- [ ] Verify upgrade and rollback instructions from the previous release
- [ ] Complete only the hardware validation that was explicitly approved

**Exit criteria:** The release is signed, documented, reproducible from its manifest, and all support claims match what was actually tested.
