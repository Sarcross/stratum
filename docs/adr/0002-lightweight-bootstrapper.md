# ADR-002: Lightweight Standalone Bootstrapper

## Status

Accepted

## Context

Stratum must be executable on minimally provisioned Debian-based
Linux systems.

Target systems may not initially contain the tools required to
retrieve, extract, or execute the provisioning framework.

Requiring users to manually install these dependencies would reduce
the convenience and portability of the project.

The bootstrap process must therefore establish the minimum execution
environment required by Stratum without duplicating the responsibilities
of the provisioning framework.

## Decision

Stratum will provide a lightweight, standalone bootstrap script
named `bootstrap.sh`.

The bootstrapper will be responsible for:

- Validating the target environment.
- Establishing temporary sudo authorization.
- Installing missing bootstrap dependencies.
- Installing and configuring APT-Fast.
- Installing Whiptail.
- Retrieving the latest published Stratum release.
- Validating and extracting the release archive.
- Launching the provisioning framework.
- Cleaning up temporary bootstrap resources.
- Propagating the provisioning framework's exit status.

The bootstrapper will not be responsible for:

- General development environment provisioning.
- Development tool selection.
- Language runtime installation.
- User-specific development configuration.
- General system upgrades.
- Provisioning module orchestration.

These responsibilities belong to the provisioning framework.

The bootstrapper should remain small and relatively stable while
the provisioning framework evolves independently.

## Consequences

### Positive

- Supports minimally provisioned target systems.
- Reduces manual installation prerequisites.
- Provides a consistent entry point.
- Separates bootstrap infrastructure from provisioning logic.
- Allows the framework to evolve independently.

### Negative

- Requires careful dependency detection.
- Introduces a separate execution lifecycle.
- Bootstrap failures must be handled before the framework is available.
- Changes to fundamental bootstrap requirements may require users
  to obtain an updated bootstrap script.
