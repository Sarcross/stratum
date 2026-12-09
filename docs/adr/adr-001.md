# ADR-001: Multi-Script Modular Architecture

## Status

Accepted

## Context

Stratum is intended to provision customizable development environments
on Debian-based Linux systems.

A single-file provisioning script offers straightforward distribution
and execution but can become increasingly difficult to maintain as
additional development tools, configuration options, and installation
procedures are introduced.

A modular architecture provides an opportunity to explore separation
of concerns, reusable components, independent testing, and centralized
orchestration.

## Decision

Stratum will use a multi-script modular architecture.

The architecture will distinguish between the following responsibilities:

- Bootstrap infrastructure.
- Provisioning orchestration.
- Shared libraries.
- Functional provisioning modules.
- Configuration management.
- Validation and testing.
- Release packaging and distribution.

A primary orchestration script will coordinate the execution of
individual provisioning modules.

Common functionality will be implemented in shared libraries rather
than duplicated across modules.

Modules should expose consistent interfaces and minimize unnecessary
coupling to other components.

## Consequences

### Positive

- Improved separation of concerns.
- Greater maintainability as the project grows.
- Reusable shared functionality.
- More focused testing and troubleshooting.
- Independent development of provisioning modules.
- Clearer architectural boundaries.

### Negative

- Increased complexity compared with a single-file script.
- Requires a distribution mechanism for multiple files.
- Requires consistent path resolution and library loading.
- Module dependencies and execution order must be managed.

The additional complexity is accepted in favour of exploring and
maintaining a modular provisioning architecture.
