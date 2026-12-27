# Architecture Decision Records

Architecture Decision Records (ADRs) capture decisions that are costly to reverse or that shape security, packaging, and the user experience.

| ADR | Title | Status |
|---|---|---|
| [0001](0001-arch-based-distribution.md) | Build Orangena as an Arch-based x86-64 distribution | Accepted |
| [0002](0002-virtualbox-first-validation.md) | Validate initial builds only in VirtualBox | Accepted |
| [0003](0003-working-name-orangena.md) | Use Orangena as the working name and Orangena AI for the assistant | Accepted |

## Creating an ADR

1. Copy the structure below into `NNNN-short-title.md`.
2. Set the status to `Proposed`.
3. Open a pull request explaining the context.
4. Once accepted, keep the original decision; supersede it with a new ADR if the decision changes.

```markdown
# ADR NNNN: Title

- **Status:** Proposed
- **Date:** YYYY-MM-DD
- **Supersedes:** None

## Context

What problem or constraint requires a decision?

## Decision

What was decided?

## Consequences

What becomes easier, what becomes harder, and what must be validated later?
```
