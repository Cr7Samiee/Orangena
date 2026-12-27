# ADR 0003: Use Orangena as the working name and Orangena AI for the assistant

- **Status:** Accepted
- **Date:** 2026-12-27
- **Supersedes:** None

## Context

The project began under the working name “OrangePi.” That name is already associated with an existing single-board-computer brand and would create avoidable confusion for a desktop distribution targeting x86-64 PCs. “OrangenaAI” was considered, but attaching “AI” to the whole product makes the operating system sound like a single AI feature and is harder to speak and protect as a brand.

Trademark and domain availability for any new name have not yet been cleared.

## Decision

1. Use **Orangena** as the working name of the distribution.
2. Use **Orangena AI** as the name of the AI assistant application.
3. Use the package prefix `orangena-` and repository name `[orangena]`.
4. Do not use “OrangePi” as the public product name. Keep it only as historical context for early design files.
5. Retain the orbital O with leaf as the core symbol and use the white symbol on the dark boot screen.
6. Complete trademark and domain checks before public release; rename if clearance fails.

## Consequences

- Documentation and package naming follow one consistent identity.
- The assistant can have its own name and interface without constraining the distribution brand.
- Early branding assets that display “OrangePI” are reference-only and must not ship in production.
- Final artwork, wordmark, fonts, and a license record are still required.
