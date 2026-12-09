# ADR-010: Latest-Only Release Distribution

## Status

Accepted

## Context

Stratum distributes versioned release artifacts through GitHub
Releases.

Supporting installation of arbitrary historical releases would
require additional bootstrap arguments, version resolution,
compatibility considerations, and testing.

The intended provisioning workflow is to execute the most recent
published framework rather than allow users to select historical
framework versions.

## Decision

The Stratum bootstrapper will always retrieve the latest published
release designated by GitHub as the latest release.

The bootstrapper will not provide:

- Release version selection.
- Historical release installation.
- Release channel selection.
- Framework downgrade functionality.

Published release artifacts will use a consistent filename,
allowing the bootstrapper to retrieve the latest artifact through
a stable GitHub Releases endpoint.

The executed framework version should be recorded for diagnostic
and traceability purposes.

The bootstrapper should resolve the latest release at execution
time rather than depend on a hardcoded framework version.

## Consequences

### Positive

- Simplifies bootstrap implementation.
- Eliminates version selection and resolution logic.
- Provides a consistent installation procedure.
- Reduces the supported bootstrap execution paths.
- Ensures standard executions use the current published framework.

### Negative

- Users cannot select an earlier framework version through
  the bootstrapper.
- Repeated executions at different times may retrieve different
  framework versions.
- A defective published release may affect subsequent bootstrap
  executions until a corrected release is published.
- Exact historical provisioning reproducibility is not guaranteed.

Release versioning remains useful for development and traceability,
even though version selection is not exposed through the bootstrapper.
