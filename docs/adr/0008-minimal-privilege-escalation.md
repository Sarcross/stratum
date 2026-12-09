# ADR-008: Minimal Privilege Escalation

## Status

Accepted

## Context

Stratum must perform operations that require administrative
privileges, including package installation and system configuration.

Other operations, such as user-specific configuration and development
tool setup, should execute under the intended user's account.

Executing the entire framework as root would increase the impact
of implementation errors and could result in incorrect file
ownership or configuration being applied to the root account.

## Decision

Stratum will execute under a standard user account with access
to sudo.

Administrative privileges will be requested only for operations
that explicitly require them.

Examples of privileged operations include:

- System package installation.
- System package index updates.
- Modification of system-wide configuration.
- Installation of system-wide executables.
- Management of system services.

Examples of unprivileged operations include:

- User-specific configuration.
- User-owned directory creation.
- User-level development tool installation.
- Interactive terminal operations.
- Release artifact retrieval and extraction.
- General provisioning orchestration.

The framework must not require execution of the entire bootstrapper
or provisioning process as root.

Stratum will not permanently modify sudo authorization policy
to facilitate provisioning.

Temporary sudo authorization is governed by ADR-015.

## Consequences

### Positive

- Reduces unnecessary privileged execution.
- Limits the impact of implementation errors.
- Preserves appropriate user file ownership.
- Ensures user-specific configuration targets the intended account.
- Maintains compatibility with existing system security policies.

### Negative

- Requires explicit identification of privileged operations.
- Requires sudo availability and appropriate user authorization.
- Privileged operations may fail if system policy restricts access.
- Some installation procedures require additional privilege
  management logic.

Stratum must respect the target system's existing authorization
and security policies.
