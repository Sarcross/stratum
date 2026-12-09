# ADR-003: POSIX-Compatible Bootstrapper

## Status

Accepted

## Context

The bootstrapper must operate on minimally provisioned Debian-based
Linux systems.

Although Bash is commonly available on these systems, requiring
Bash-specific functionality before bootstrap dependencies have been
validated introduces an unnecessary initial dependency.

The POSIX shell provides a broadly available execution environment
suitable for lightweight bootstrap operations.

## Decision

The Stratum bootstrapper will be implemented using POSIX-compatible
shell syntax.

The bootstrap script will use the following interpreter declaration:

    #!/bin/sh

The bootstrapper must not depend on Bash-specific language features.

Examples of features to avoid include:

- Bash arrays.
- Double-bracket conditional expressions.
- Process substitution.
- Bash-specific parameter expansion.
- Bash-specific function declaration syntax.

The bootstrapper may invoke external system utilities and install
additional dependencies required by the provisioning framework.

The provisioning framework itself may use Bash once its availability
has been established.

## Consequences

### Positive

- Reduces initial runtime dependencies.
- Improves compatibility with minimal installations.
- Supports systems where `/bin/sh` is provided by Dash.
- Maintains a clear compatibility boundary between bootstrap and
  provisioning code.

### Negative

- POSIX shell provides fewer language features than Bash.
- Some operations require more explicit implementations.
- Bootstrap code must be tested against a POSIX-compatible shell
  rather than exclusively against Bash.

The POSIX compatibility requirement applies to the bootstrapper
and does not restrict the implementation language of subsequent
provisioning components.
