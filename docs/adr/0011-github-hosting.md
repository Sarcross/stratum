# ADR-011: GitHub Hosting

## Status

Accepted

## Context

Stratum requires centralized source control, release distribution,
and infrastructure for future automated testing and packaging.

The hosting platform should support straightforward retrieval of
release artifacts without requiring Git or specialized repository
clients on target systems.

Maintaining independent source control and artifact hosting
infrastructure would introduce unnecessary administrative overhead.

## Decision

Stratum will use GitHub as its primary source control and
release hosting platform.

The repository will be publicly accessible to support anonymous
retrieval of bootstrap scripts and release artifacts.

GitHub will provide the foundation for:

- Git-based source control.
- Project documentation.
- Issue tracking.
- Versioned releases.
- Release artifact distribution.
- Automated validation and release packaging through GitHub Actions.

The standard bootstrap process will not require GitHub credentials
or an authenticated GitHub client.

Credentials, secrets, private configuration, and other sensitive
information must not be committed to the public repository.

## Consequences

### Positive

- Provides centralized source control and release management.
- Supports anonymous artifact downloads.
- Reduces infrastructure maintenance requirements.
- Integrates source control with automated workflows.
- Supports straightforward project collaboration.

### Negative

- Introduces a dependency on GitHub availability.
- Introduces a dependency on GitHub release distribution behaviour.
- Public repository contents are accessible to third parties.
- Changes to GitHub infrastructure may require bootstrap updates.

GitHub-specific distribution details should remain concentrated
within the bootstrap and release management components where practical.
