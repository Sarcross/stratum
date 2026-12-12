# ADR-007: Interactive Component Selection

## Status

Accepted

## Context

Different development environments require different combinations
of tools, language runtimes, utilities, and configuration.

Installing every supported component would introduce unnecessary
dependencies and reduce the flexibility of Stratum.

An interactive component selection interface allows users to
customize the provisioning process according to their requirements.

Future use cases may require predefined environment profiles,
persistent configuration files, and unattended execution.

Implementing these mechanisms independently would risk duplicating
configuration and orchestration logic.

## Decision

Stratum will initially provide interactive component selection
through a Whiptail-based terminal interface.

Interactive selections will populate a unified internal configuration
model representing the requested provisioning components and their
associated parameters.

The configuration model will remain independent of the mechanism
used to populate it.

The first implementation of component selection will support:

- Interactive component selection.
- Default component selections.
- Configuration validation.
- Provisioning based on the resulting configuration.

The architecture must accommodate future support for:

- Predefined environment profiles.
- Persistent user-supplied configuration files.
- Configuration import and export.
- Unattended provisioning.

Predefined profiles should use the same configuration model as
persistent user-supplied configuration files.

Provisioning modules must not depend on whether configuration
originated from an interactive interface, a predefined profile,
or a configuration file.

Persistent configuration files, when implemented, should be parsed
and validated rather than executed as arbitrary shell code.

## Consequences

### Positive

- Provides a flexible interactive provisioning experience.
- Avoids unnecessary component installation.
- Maintains separation between user interaction and provisioning.
- Establishes a foundation for future unattended execution.
- Allows predefined profiles and custom configuration to share
  a common implementation.

### Negative

- Requires an internal configuration representation.
- Component selections and dependencies must be validated.
- Interactive execution requires a suitable terminal.
- Unattended execution is not supported by the initial implementation.

The [release roadmap](../roadmap.md) schedules the first implementation
of interactive selection for v0.2.0. The v0.1.0 proof of architecture
provides only a welcome dialog.
