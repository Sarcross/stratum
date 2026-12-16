# CONTRACT-ORCHESTRATOR: Minimal provisioning orchestrator

## 1. Metadata

| Field | Value |
|---|---|
| Contract Identifier | CONTRACT-ORCHESTRATOR |
| Component | Provisioning orchestrator (`setup.sh`) |
| Status | Accepted |
| Implementation Status | Implemented, independent review complete, Lubuntu checks pending |
| Issue | [#9](https://github.com/Sarcross/stratum/issues/9) |
| Milestone and release | M4, v0.1.0 |
| Created | 2026-12-14 |
| Last Updated | 2026-12-15 |

## 2. Purpose

Demonstrate that the bootstrapper can start the extracted framework,
present its version in one interactive welcome dialog and receive the
framework's exit status. Acknowledgement ends the v0.1.0 workflow.

## 3. Architectural Context

[Architecture §§7, 8 and 13](../architecture.md) and the
[M4 roadmap](../roadmap.md) define the entry point and release scope.

- [ADR-001](../adr/0001-modular-architecture.md) and
  [ADR-014](../adr/0014-whiptail-terminal-interface.md) separate
  orchestration from terminal presentation.
- [ADR-004](../adr/0004-versioned-release-artifacts.md) and
  [ADR-010](../adr/0010-latest-release-distribution.md) require an
  identifiable release. Bootstrap selects the latest release.
- [ADR-006](../adr/0006-safe-reexecution.md) and
  [ADR-008](../adr/0008-minimal-privilege-escalation.md) guide repeated
  execution and privilege boundaries.

## 4. Responsibilities

- [CONTRACT-BOOTSTRAP §§8.5, 13–14](bootstrap.md) governs extraction,
  launch, signal forwarding, workspace cleanup and propagation of the
  observed framework process status.
- M4 owns initialization, version identification, welcome content,
  interpretation of the UI result and framework termination.
- [CONTRACT-UI §§6, 8, 13–14](ui.md) governs terminal checks, Whiptail
  invocation, layout and acknowledgement reporting.

Selection, configuration, modules, package operations, summaries, additional
libraries, release packaging, publication and bootstrap changes are out of scope.

## 5. Execution Context

| Concern | Requirement |
|---|---|
| Environment | Debian-based Linux with an interactive foreground terminal |
| Interpreter | Bash |
| Identity | Invoking standard user, without elevation |
| Invocation | Bootstrap launches a separate process from the extracted release root |
| Lifetime | Bootstrap retains the workspace until the framework exits |

## 6. Preconditions

| ID | Precondition | Validation |
|---|---|---|
| PRE-001 | Bootstrap supplies a trusted release root, executable entry point and Bash. | Bootstrap checks the release layout and launches the entry point. |
| PRE-002 | Version data and the UI library are usable. | M4 validates the file contents and library interface before requesting display. |
| PRE-003 | Standard input and output share the foreground terminal. Whiptail is available. | M4 preserves the inherited streams. The UI library checks terminal descriptors, `TERM` and command availability. |

## 7. Dependencies

### 7.1 Internal Dependencies

The release supplies `VERSION` and `lib/ui.sh`. M4 consumes
`ui_message "$title" "$message"` under [CONTRACT-UI §8.2](ui.md#82-function-interfaces).

### 7.2 External Dependencies

Bootstrap establishes Bash and Whiptail. Only the UI library invokes Whiptail.

## 8. Public Interfaces

### 8.1 Executable Entry Points

Run `./setup.sh` once without arguments from the release root. Sourcing
is unsupported. The interface provides terminal presentation, diagnostics
on standard error and the process status in §14. It promises no
machine-readable standard output.

### 8.2 Function Interfaces

None exposed.

### 8.3 Environment Variables

No Stratum variables are required or exported. The library uses `PATH`
and `TERM` under CONTRACT-UI. Environment values cannot select a release,
override its version or substitute a different library.

### 8.4 Configuration Interface

None.

### 8.5 File and Directory Interfaces

All paths are relative to the trusted extracted root supplied by bootstrap.

| Path | Required input |
|---|---|
| `setup.sh` | Readable, executable regular Bash script |
| `VERSION` | Readable regular file containing the framework version |
| `lib/ui.sh` | Readable regular Bash library defining `ui_message` |

The complete `VERSION` file MUST contain three nonempty groups of ASCII
decimal digits separated by literal dots, optionally followed by one
final LF. For example, [the repository file](../../VERSION) contains
`0.1.0`. The `v` prefix belongs to the release tag. Reject all other
bytes, including spaces, extra lines, carriage returns and NULs.

## 9. Behavioural Requirements

The [contract conventions](index.md) define requirement language.

| ID | Requirement | Source |
|---|---|---|
| ORCHESTRATOR-001 | M4 MUST reject unexpected arguments and privileged execution before loading the UI library or requesting display. | #9, ADR-008 |
| ORCHESTRATOR-002 | M4 MUST read and validate the complete version under §8.5 on every invocation and report the validated version on standard error before display. It MUST NOT hardcode a release version or use a fallback. | #9, ADR-004, ADR-010 |
| ORCHESTRATOR-003 | M4 MUST successfully source the release's `lib/ui.sh` and verify that it provides the `ui_message` function. Any initialization failure MUST stop execution before a dialog call. | CONTRACT-UI §§6, 8.5 |
| ORCHESTRATOR-004 | After initialization, M4 MUST call `ui_message` synchronously exactly once with a nonempty single-line title and nonempty plain-text welcome message. Together they MUST identify Stratum and show the validated version. Neither argument may contain terminal control sequences. | #9, CONTRACT-UI §8.2 |
| ORCHESTRATOR-005 | M4 MUST explicitly check the return even with Bash errexit enabled. Only zero means acknowledgement. M4 MUST finish without retry, further prompts or provisioning. | CONTRACT-UI §§8.2, 14 |
| ORCHESTRATOR-006 | M4 MUST handle interruption under §§13–14 and finish all use of the terminal and workspace by its children before returning control to bootstrap. | CONTRACT-BOOTSTRAP §§8.5, 13–14 |

## 10. Execution Lifecycle

1. Check invocation and user context.
2. Validate and report the executing version.
3. Load the UI library and verify its function.
4. Request one welcome dialog and wait for the outcome.
5. Return the framework status. Failure or interruption stops progression.

## 11. Privilege Requirements

All operations run as the invoking standard user. M4 MUST NOT invoke
sudo, manage authorization or depend on cached credentials.

## 12. Security Invariants

Under [Security](../security.md), the following apply to every outcome.

| ID | Invariant | Verification |
|---|---|---|
| SEC-001 | M4 MUST load framework files only from the trusted release root and treat version bytes solely as data. | Check file resolution and reject shell expressions and control bytes without evaluating or echoing them. |
| SEC-002 | M4 MUST NOT access the network, manage packages, modify system configuration or persist framework state. | Inspect operations and compare state across runs. |
| SEC-003 | M4 MUST leave release files, temporary workspace cleanup and bootstrap helpers under bootstrap ownership. | Verify the release remains intact when M4 exits and bootstrap can perform cleanup. |

## 13. Failure Behaviour

| Condition | Required response |
|---|---|
| Invalid invocation, user context, version or library | Identify the failed condition on standard error, omit unvalidated content and stop before display. |
| UI returns nonzero | Preserve available diagnostics and report no acknowledgement without inferring deliberate cancellation. Do not retry. |
| Whiptail alone is interrupted | If the library returns failure, handle it as no acknowledgement. |
| M4 receives HUP, INT or TERM, including a forwarded signal | Stop further work, ensure any active dialog terminates and wait for it to finish. Return the signal outcome even if the UI also reports a result. |

Escape and internal Whiptail errors can both produce status 255.
The library normalizes these outcomes. M4 cannot distinguish their causes.

## 14. Exit and Return Status

| Framework status | Meaning |
|---|---|
| `0` | Initialization succeeded and the user acknowledged the dialog. |
| `1` | Invocation or initialization failed, or the UI returned nonzero. |
| `129` | M4 received SIGHUP. |
| `130` | M4 received SIGINT. |
| `143` | M4 received SIGTERM. |

The first handled signal takes precedence over the ordinary result.
M4 MUST NOT reconstruct raw Whiptail statuses. Bootstrap propagates
the exact observed process status, including unexpected termination.

## 15. Postconditions

### 15.1 Successful Execution

One dialog was acknowledged. No provisioning was authorized or performed.

### 15.2 Unsuccessful Execution

No success is reported. No further interaction or provisioning occurs.
On either outcome, no framework child or pending workspace access remains.

## 16. Safe Re-Execution

Each invocation MUST use the current release files and evaluate the current
UI result independently. Prior success, failure or interruption MUST NOT
suppress a later welcome dialog or affect its status.

### Verification

Follow [Testing](../testing.md) and [Development standards](../development-standards.md).

- Check Bash syntax and ShellCheck. Inspect privilege and ownership boundaries.
- Use isolated release fixtures to verify invocation, two distinct valid
  versions, malformed and unreadable inputs, failed sourcing and a missing
  function. Confirm initialization failures produce diagnostics and no UI call.
- Check welcome arguments, invocation count, diagnostics, acknowledgement,
  UI failures, child-only interruption and signals delivered to M4 during
  display. Verify statuses, child termination and safe retries.
- Exercise bootstrap with controlled release fixtures. Verify terminal
  handoff, exact status propagation and cleanup separately.
- In a disposable Lubuntu guest verify real rendering, OK, Escape,
  interruption and terminal usability after return. Record limitations
  and obtain independent review. Live release validation remains in the
  [M2 checklist](../../tests/integration/bootstrap.md#remaining-m2-checks).

## 17. Implementation References

[PLAN-0005](../plans/0005-provisioning-orchestrator.md) covers implementation and validation for issue #9.

## 18. Change History

| Date | Change | Rationale | Approval |
|---|---|---|---|
| 2026-12-14 | Initial proposal | Define the v0.1.0 welcome workflow for #9 | Accepted by the maintainer |

## 19. Acceptance Record

| Field | Value |
|---|---|
| Status | Accepted |
| Accepted By | Project maintainer |
| Acceptance Date | 2026-12-14 |
| Acceptance Conditions | None recorded |
