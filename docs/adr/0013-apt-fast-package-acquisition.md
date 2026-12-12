# ADR-013: APT-Fast Package Acquisition

## Status

Accepted

## Context

Development environment provisioning may require downloading
a substantial number of system packages.

Sequential or otherwise limited package acquisition can increase
the time required to provision a development environment.

APT-Fast provides concurrent package acquisition through aria2
while retaining the underlying APT package management ecosystem.

Establishing APT-Fast during bootstrap allows subsequent provisioning
operations to benefit from concurrent package downloads.

## Decision

Stratum will install and configure APT-Fast during the bootstrap
process.

The bootstrapper will establish the dependencies required by
APT-Fast using the native APT package management tools.

APT-Fast will use apt-get as its underlying package manager and
aria2 for concurrent package acquisition.

Subsequent system package installation operations managed by
Stratum should use APT-Fast where supported.

Package management operations should be exposed through shared
framework functionality rather than duplicated across individual
provisioning modules.

APT-Fast configuration will establish appropriate concurrent
download and connection settings.

Concurrency values may be adjusted during implementation and
performance validation.

Stratum will not:

- Replace the system's native APT executables.
- Globally alias APT commands to APT-Fast.
- Introduce incompatible package repositories.
- Bypass normal APT package authentication mechanisms.

The native APT tools will remain available for operations that
do not require or support APT-Fast.

## Consequences

### Positive

- Improves potential package acquisition throughput.
- Reduces provisioning time where concurrent downloads are beneficial.
- Retains the existing APT package management ecosystem.
- Provides a consistent package acquisition mechanism.
- Centralizes package management behaviour.

### Negative

- Introduces additional bootstrap dependencies.
- Requires APT-Fast installation and configuration.
- Availability and installation procedures may differ between
  Debian-based distributions.
- Excessive concurrency may cause repository throttling or
  unnecessary network contention.
- Download acceleration does not improve every package management
  operation.

Select and approve the APT-Fast installation source and verification
method during bootstrapper planning. Concurrency defaults may be
tuned during implementation and performance validation.
