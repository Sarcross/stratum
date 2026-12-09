# ADR-006: Safe Re-Execution

## Status

Accepted

## Context

Provisioning operations may fail because of network interruptions,
package repository availability, dependency conflicts, or unexpected
system conditions.

Users may also wish to execute Stratum against an existing development
environment to install additional components.

Strict idempotency would require every provisioning operation to
produce an identical resulting state when executed repeatedly.

Implementing strict desired-state reconciliation would introduce
complexity beyond the intended scope of Stratum.

However, assuming that every execution occurs on a clean system
would make recovery from partial failures unnecessarily difficult.

## Decision

Stratum provisioning modules must support safe re-execution.

Repeated execution must not:

- Duplicate managed configuration entries.
- Corrupt existing installations.
- Unintentionally overwrite user configuration.
- Unintentionally destroy user data.
- Require a clean operating system installation after ordinary
  provisioning failures.

Modules should inspect the relevant system state before performing
operations that may conflict with existing installations or
configuration.

Existing resources should be reused where appropriate.

Strict idempotency and comprehensive desired-state reconciliation
are not required.

Persistent completion markers are not required for the initial
implementation. Modules should preferentially inspect actual system
state when determining whether an operation is necessary.

## Consequences

### Positive

- Supports recovery from partial provisioning failures.
- Allows additional components to be installed later.
- Reduces the risk of repeated execution.
- Avoids the complexity of a full configuration management system.
- Improves reliability on previously provisioned systems.

### Negative

- Modules must account for existing system state.
- Some operations require explicit existence and compatibility checks.
- Repeated execution may produce different results when upstream
  package versions or external resources change.
- Safe re-execution requires additional validation and testing.

Stratum is a provisioning framework rather than a comprehensive
desired-state reconciliation system.
