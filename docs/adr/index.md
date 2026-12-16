# Architecture Decision Records

This directory contains the Architecture Decision Records (ADRs) for
Stratum.

ADRs document significant architectural decisions, their motivating
context, and their consequences. They provide a historical record of
the project's architectural evolution.

## Decision Register

| ID | Decision | Status |
|---|---|---|
| [ADR-001](0001-modular-architecture.md) | Multi-script modular architecture | Accepted |
| [ADR-002](0002-lightweight-bootstrapper.md) | Lightweight standalone bootstrapper | Accepted |
| [ADR-003](0003-posix-shell-bootstrapper.md) | POSIX-compatible bootstrapper | Accepted |
| [ADR-004](0004-versioned-release-artifacts.md) | Versioned release artifacts | Accepted |
| [ADR-005](0005-debian-platform-support.md) | Debian-based platform support | Accepted |
| [ADR-006](0006-safe-reexecution.md) | Safe re-execution | Accepted |
| [ADR-007](0007-component-selection.md) | Interactive component selection | Accepted |
| [ADR-008](0008-minimal-privilege-escalation.md) | Minimal privilege escalation | Accepted |
| [ADR-009](0009-release-integrity.md) | Release integrity validation | Accepted |
| [ADR-010](0010-latest-release-distribution.md) | Latest-only release distribution | Accepted |
| [ADR-011](0011-github-hosting.md) | GitHub hosting | Accepted |
| [ADR-012](0012-tar-gz-distribution.md) | Tar.gz distribution format | Accepted |
| [ADR-013](0013-apt-fast-package-acquisition.md) | APT-Fast package acquisition | Accepted |
| [ADR-014](0014-whiptail-terminal-interface.md) | Whiptail terminal interface | Accepted |
| [ADR-015](0015-sudo-authorization-lifecycle.md) | Sudo authorization lifecycle | Accepted |
| [ADR-016](0016-virtualbox-guest-additions.md) | VirtualBox Guest Additions during bootstrap | Accepted |
| [ADR-017](0017-host-package-policy.md) | Trust the host package configuration during bootstrap | Accepted |

## ADR Format

Each ADR contains the following sections:

- **Status:** The current state of the decision.
- **Context:** The circumstances motivating the decision.
- **Decision:** The architectural approach selected.
- **Consequences:** The benefits, limitations, and implications.

## Decision Lifecycle

An ADR may have one of the following statuses:

- **Proposed:** Under consideration.
- **Accepted:** Approved for implementation.
- **Deprecated:** No longer recommended.
- **Superseded:** Replaced by a subsequent ADR.
- **Rejected:** Considered but not adopted.

Accepted ADRs should be retained as historical records. Significant
changes to an accepted decision should be documented in a new ADR
that references and supersedes the original.

## Naming Convention

ADR filenames use a four-digit sequential identifier followed by
a descriptive kebab-case title.

Example:

`0001-modular-architecture.md`
