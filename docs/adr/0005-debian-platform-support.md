# ADR-005: Debian-Based Platform Support

## Status

Accepted

## Context

Supporting multiple Linux distribution families introduces
considerable implementation complexity.

Different distribution families use different package managers,
package names, repository structures, configuration conventions,
and system administration procedures.

Stratum is initially intended to provision development environments
on Debian-based Linux systems, with Lubuntu serving as the primary
development and validation target.

Supporting unrelated distribution families would introduce complexity
without addressing an established project requirement.

## Decision

Stratum will exclusively target Debian-based Linux distributions.

The framework will use the APT package management ecosystem and
associated Debian package management utilities.

Stratum will not initially implement support for:

- Fedora-based distributions.
- Arch-based distributions.
- RPM-based package management.
- Pacman-based package management.
- Other unrelated Linux distribution families.

The framework should detect relevant distribution and release
information where installation behaviour may differ.

Debian-based distributions must not be assumed to provide identical
package names, versions, repositories, or system configurations.

Platform compatibility will be validated incrementally.

## Consequences

### Positive

- Significantly reduces implementation complexity.
- Eliminates the need for multiple package manager adapters.
- Provides a consistent package management foundation.
- Reduces the initial testing scope.
- Allows greater focus on provisioning functionality.

### Negative

- Limits the supported operating system ecosystem.
- Distribution-specific differences still require consideration.
- Supporting additional distribution families would require
  subsequent architectural changes.

Membership in the Debian distribution family does not automatically
guarantee compatibility with Stratum.
