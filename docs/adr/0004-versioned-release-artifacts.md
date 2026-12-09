# ADR-004: Versioned Release Artifacts

## Status

Accepted

## Context

Stratum requires a distribution mechanism that separates development
activity from published provisioning releases.

Distributing directly from the development branch would expose
target systems to incomplete, experimental, or unvalidated changes.

Versioned releases provide identifiable distribution artifacts and
a historical record of published framework revisions.

GitHub Releases provides infrastructure for associating release
artifacts with repository tags.

## Decision

Stratum will distribute versioned release artifacts through
GitHub Releases.

Published releases will be associated with Git tags identifying
the corresponding framework version.

The release artifact will use a consistent filename:

    stratum.tar.gz

The framework version will be included within the release artifact
so that the executed version can be identified and recorded.

Release packaging and publication should be automated through
GitHub Actions as the project matures.

The bootstrapper will not expose release version selection to users.
Release selection is governed by ADR-010.

Versioning exists primarily to support development, release management,
diagnostics, and traceability.

## Consequences

### Positive

- Separates development activity from published releases.
- Provides identifiable framework revisions.
- Supports automated release packaging.
- Improves troubleshooting and execution traceability.
- Retains historical release artifacts.
- Allows experimental changes without immediately affecting users.

### Negative

- Requires release management procedures.
- Requires a packaging process.
- Changes must be published before becoming available through
  the standard bootstrap process.
- Historical release availability does not imply support for
  selecting or installing historical versions.

GitHub Releases is accepted as the release management mechanism
because it integrates with the selected repository hosting platform.
