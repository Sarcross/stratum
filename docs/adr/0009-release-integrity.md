# ADR-009: Release Integrity Validation

## Status

Accepted

## Context

The Stratum bootstrapper retrieves and executes a remotely hosted
release artifact.

Executing incomplete, malformed, or unexpected artifacts could
result in provisioning failures or unintended system modifications.

Comprehensive cryptographic release verification would introduce
additional implementation complexity, release infrastructure,
and potentially key management requirements.

The initial implementation requires a proportionate validation
mechanism consistent with the lightweight bootstrapper objective.

## Decision

Stratum will initially rely on HTTPS transport security and
structural release artifact validation.

The bootstrapper must:

- Retrieve release artifacts over HTTPS.
- Validate HTTPS certificates.
- Restrict download redirects to HTTPS.
- Detect HTTP and download failures.
- Download artifacts into a private temporary working directory.
- Validate archive readability before extraction.
- Reject unsafe archive paths and extraction entries.
- Validate the expected provisioning entry point.
- Execute only successfully downloaded and extracted artifacts.
- Clean up temporary release artifacts after execution.

Archive extraction must occur without administrative privileges.

The initial implementation will not require:

- Independently published SHA-256 checksums.
- Cryptographically signed release artifacts.
- Public key distribution.
- Build provenance attestations.

These mechanisms may be introduced in subsequent releases if
project requirements justify the additional complexity.

GitHub and the security of the Stratum repository constitute
the initial release distribution trust boundary.

## Consequences

### Positive

- Maintains a lightweight bootstrap process.
- Detects incomplete or malformed release artifacts.
- Reduces risks associated with unsafe archive extraction.
- Avoids introducing cryptographic key management.
- Requires relatively few additional dependencies.

### Negative

- Does not independently authenticate the artifact publisher.
- Does not protect against compromise of the trusted repository
  or release publishing infrastructure.
- Structural validation cannot establish that artifact contents
  are safe or free from malicious modifications.
- Additional verification mechanisms may be necessary if the
  project's distribution or security requirements change.

The accepted validation mechanism is not equivalent to
cryptographic artifact authentication.
