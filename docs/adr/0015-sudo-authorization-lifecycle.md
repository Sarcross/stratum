# ADR-015: Sudo Authorization Lifecycle

## Status

Accepted

## Context

Stratum performs multiple administrative operations throughout
bootstrap and provisioning.

Repeated sudo authentication prompts would interrupt the
provisioning workflow and reduce the usability of the interactive
terminal interface.

Running the entire framework as root would conflict with the
minimal privilege escalation requirements established in ADR-008.

Sudo provides temporary authorization caching that can be
refreshed during execution, subject to system security policy.

## Decision

Stratum will establish temporary sudo authorization during
the bootstrap process.

The bootstrapper will initially validate sudo authorization using:

    sudo -v

After successful authentication, Stratum will maintain a temporary
sudo authorization keep-alive mechanism during execution.

The keep-alive mechanism will:

- Periodically refresh cached sudo authorization.
- Use non-interactive authorization refresh operations.
- Avoid requesting credentials from a background process.
- Remain active only during the Stratum execution lifecycle.
- Terminate when provisioning completes, fails, or is interrupted.

The bootstrapper will retain ownership of the keep-alive process
while the provisioning framework executes.

Stratum will continue to invoke sudo explicitly for operations
requiring administrative privileges.

Stratum will not:

- Store or retain the user's password.
- Pass passwords through command-line arguments.
- Permanently modify sudoers configuration.
- Disable sudo authentication requirements.
- Leave an authorization refresh process running after execution.

The implementation must respect the target system's existing
sudo authorization and timestamp policies.

If authorization expires or cannot be maintained, the framework
must handle the condition explicitly rather than assume continued
administrative access.

## Consequences

### Positive

- Reduces repeated authentication prompts.
- Improves interactive provisioning usability.
- Supports targeted privilege escalation.
- Avoids storing user credentials.
- Avoids permanent changes to authorization policy.

### Negative

- Requires background process lifecycle management.
- Requires reliable cleanup and signal handling.
- Cached authorization remains available during provisioning.
- Sudo timestamp policies may differ between target systems.
- Continued authorization cannot be guaranteed under every
  system security policy.

Temporary sudo authorization is an execution convenience and
does not override the target system's security requirements.
