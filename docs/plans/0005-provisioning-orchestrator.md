# PLAN-0005: Minimal provisioning orchestrator

## 1. Metadata

| Field | Value |
|---|---|
| Plan Identifier | PLAN-0005 |
| Status | Proposed |
| GitHub Issue | [#9](https://github.com/Sarcross/stratum/issues/9) |
| Milestone | M4 — Provisioning orchestrator |
| Target Release | v0.1.0 |
| Component | `setup.sh` |
| Created | 2026-12-14 |
| Last Updated | 2026-12-14 |

## 2. Objective

Complete the framework side of the v0.1.0 bootstrap handoff. Identify the
extracted release, display one informational welcome dialog and return a
reliable process status. Acknowledgement ends the run.

## 3. References

- [CONTRACT-ORCHESTRATOR](../contracts/orchestrator.md), especially §§8–16
- [CONTRACT-BOOTSTRAP](../contracts/bootstrap.md) §§8.5, 13–14 and [CONTRACT-UI](../contracts/ui.md) §§6, 8, 13–14
- [Architecture §§7–8, 13](../architecture.md), [roadmap](../roadmap.md) and [ADR register](../adr/index.md)
- [Development standards](../development-standards.md), [security](../security.md) and [testing](../testing.md)
- [Bootstrap validation](../../tests/integration/bootstrap.md) and [UI validation](../../tests/integration/ui.md)

## 4. Current Context

At `b98439b`, [bootstrap.sh](../../bootstrap.sh) launches the executable
from the extracted root without arguments, preserves terminal input,
forwards signals to the framework PID and returns the observed status.
[VERSION](../../VERSION) contains `0.1.0` with a final LF.
[lib/ui.sh](../../lib/ui.sh) synchronously runs Whiptail and returns 0 or 1.
The bootstrap suite substitutes an inert child. The UI suite exercises the
library alone. Neither exercises the missing framework entry point.

## 5. Scope

- [ ] Add executable `setup.sh` and isolated tests in `tests/unit/setup.sh`.
- [ ] Extend `tests/unit/bootstrap.sh` with a controlled M4 handoff and
      `tests/fixtures/ui-whiptail.sh` with controlled interruption cases.
- [ ] Add `tests/integration/setup.md`, update `docs/testing.md` and
      `README.md`, and maintain plan status, evidence and contract references.

Exclude changes to production bootstrap or UI code, new libraries, selection,
configuration, modules, package management, summaries, distribution tooling,
publication and live M2 acceptance.

## 6. Requirements

### 6.1 Functional Requirements

| ID | Requirement | Source |
|---|---|---|
| FR-001 | Reject arguments and elevated execution before library loading. | ORCHESTRATOR-001 |
| FR-002 | Validate the complete release version and report it on stderr before display. | ORCHESTRATOR-002 |
| FR-003 | Load the trusted library and verify its function before use. | ORCHESTRATOR-003 |
| FR-004 | Request one synchronous welcome identifying Stratum and its version. Explicitly check acknowledgement. | ORCHESTRATOR-004, ORCHESTRATOR-005 |
| FR-005 | Preserve the first handled signal outcome and finish all child activity before exit. | ORCHESTRATOR-006, §§13–14 |

### 6.2 Non-Functional Requirements

| ID | Requirement | Source |
|---|---|---|
| NFR-001 | Preserve user data, release files, terminal access and bootstrap ownership. Keep diagnostics safe. | SEC-001–003 |
| NFR-002 | Evaluate each invocation independently, including retries after failure or interruption. | CONTRACT-ORCHESTRATOR §16 |
| NFR-003 | Verify offline handoff and real terminal behaviour separately. | Issue #9 |

### 6.3 Architectural Constraints

ADR-001 and ADR-014 reserve presentation for the UI library. ADR-004 and
ADR-010 leave release selection to bootstrap. ADR-006 and ADR-008 guide
safe retries and standard-user execution.

### 6.4 Compatibility Requirements

Use `#!/usr/bin/env bash` for M4 on the supported Debian-based environment.
Keep the bootstrap harness POSIX-compatible. Preserve terminal descriptors
and the existing two-argument UI interface. Limit claims to tested targets.

## 7. Assumptions and Open Questions

### 7.1 Assumptions

| ID | Assumption | Impact if Incorrect | Status |
|---|---|---|---|
| AS-001 | Bootstrap provides a stable trusted root and foreground terminal. | Initialization or display fails. | Contracted, verify with fixtures |
| AS-002 | Bash supervision can terminate the active dialog on a signal sent only to M4 while preserving terminal input. | A blocked dialog can delay bootstrap cleanup. | Verify early in stage 2 |

### 7.2 Open Questions

No outstanding contract decision. If AS-002 requires a new dependency or
a change to an accepted interface, record the evidence and seek approval
before expanding scope.

## 8. Implementation Approach

### Stage 1 — Initialization and negative tests

- [ ] Start an ordinary-user harness with private release copies, a clean
      environment, restricted command lookup and cleanup on exit. Keep
      sentinel files outside the release to detect unexpected sourcing or calls.
- [ ] Check invocation and effective identity first. Use explicit paths from
      the supplied release root. Require readable regular inputs. Reject
      links that redirect framework reads outside the release.
- [ ] Read the first version line literally, allowing EOF without LF.
      Match three nonempty ASCII digit groups with literal dots in the C
      locale. Compare the original bytes with the validated candidate
      rendered with and without one LF using `cmp`. Check read and comparison
      errors. This catches NULs Bash may discard and extra trailing lines.
      Use a fixed format to print only the validated version to stderr.
- [ ] Clear any inherited `ui_message` function, check sourcing of
      `./lib/ui.sh` and verify a function was defined. Cover a library that
      defines the function then returns failure and one that silently omits it.

### Stage 2 — Welcome, supervision and interruption

- [ ] First exercise a blocking fixture in a pseudo-terminal. Signal only the
      framework PID and require completion without a keystroke. A Bash trap
      deferred during a foreground external command can leave the dialog
      waiting indefinitely.
- [ ] Install HUP, INT and TERM handlers before initialization. Latch the
      first handled status and prevent further stages. Supervise a single
      Bash child that calls the library synchronously. Explicitly preserve
      terminal stdin for that child and wait for completion in M4.
- [ ] Use an interruptible wait and track only the owned UI child and its
      active dialog. On interruption, stop the dialog and allow its caller
      to reap it. Recheck pending signals around launch and repeat interrupted
      waits until completion. Never signal the shared foreground group or
      leave an orphan by stopping only the wrapper. Verify ownership and
      launch/exit races before relying on the supervision mechanism.
- [ ] Pass a quoted single-line title and plain welcome text containing
      the validated version. Check the call in a conditional, preserve
      stderr and map outcomes under §11. Reuse the UI fixture and
      `script` pseudo-terminal pattern from [the UI suite](../../tests/unit/ui.sh).
      Add readiness markers, bounded waits and teardown for failed tests.

### Stage 3 — Offline handoff and regression checks

- [ ] Retain the existing simulated child cases. Stage the actual executable,
      version and library before the [bootstrap harness](../../tests/unit/bootstrap.sh)
      changes directory. Use a separate local archive with root-level
      `setup.sh`, `VERSION` and `lib/ui.sh` through the mocked download.
- [ ] Run the verified sandbox copy under a pseudo-terminal with the
      controlled Whiptail fixture. The existing runner redirects stdout
      and expects a simulated launch marker. Use a dedicated case that
      observes fixture calls and version diagnostics instead. Keep all
      package, privilege and network doubles in force.
- [ ] Exercise acknowledgement, no acknowledgement, invalid version and
      a signal sent to bootstrap during display. Compare framework and
      parent statuses using test-only observation in the sandbox copy.
      Assert helper termination and empty workspace independently of status.
      Run regressions and document repeatable commands.

### Stage 4 — Documentation, review and interactive evidence

- [ ] Document the supported entry point and its limits. Link the disposable
      guest procedure and keep published-release checks in M2.
- [ ] Record automated results and submit the actual diff for independent
      review. Resolve blocking findings and repeat affected checks.
- [ ] In a disposable Lubuntu snapshot, run from a trusted release layout
      as a standard user with Bash and Whiptail available. Record revision,
      guest and tool versions, terminal type, dimensions and initial settings.
      Verify visible content, OK, Escape, Ctrl+C and a forwarded-style signal
      directed only to M4. Capture statuses immediately, compare terminal
      settings and check prompt, echo and retry. Record limitations and
      restore the snapshot under the authorized procedure.

## 9. Dependencies

### 9.1 Internal Dependencies

All three contracts in §3 are accepted. Use the existing version file,
UI implementation, bootstrap sandbox and Whiptail fixture.

### 9.2 External Dependencies

Use existing Bash, Whiptail and `cmp` from the bootstrap environment.
The tests reuse util-linux `script`, GNU tar, gzip, coreutils and the
existing shell validation tools. No dependency installation is proposed.

### 9.3 Implementation Prerequisites

Maintainer approval of this plan is pending. Disposable guest access is
needed for interactive validation. Publication is only needed for the
separate [M2 live checks](../../tests/integration/bootstrap.md#remaining-m2-checks).

## 10. Security and Operational Considerations

Treat version bytes as data. Never evaluate or reproduce rejected content.
Use fresh restricted fixtures, no host command fallback for doubles and
no persistent framework state. Keep signal targets confined to owned
processes. Leave the extracted workspace and authorization helper to bootstrap.

### 10.1 Privileged Operations

None. Verify the privileged invocation guard by inspection and controlled
simulation in a disposable test copy. Never run the suite as root.

### 10.2 External Operations

No network, publication or actual provisioning is needed. Never run live
bootstrap on WSL. The guest procedure exercises M4 with existing prerequisites.

## 11. Failure Handling and Recovery

| Observation | Response |
|---|---|
| Invalid invocation, version or library | Diagnose the stage on stderr, request no dialog and exit 1. |
| UI returns 0 without interruption | Exit 0 after the dialog finishes. |
| UI fails, including child-only interruption | Preserve diagnostics, report no acknowledgement and exit 1. Escape and errors can both yield Whiptail status 255. |
| M4 handles HUP, INT or TERM | Finish child shutdown and return 129, 130 or 143 respectively. The first handled signal overrides the UI result. |

Do not retry internally. Each subsequent invocation reads current inputs
and starts without prior completion state.

## 12. Acceptance Criteria

| ID | Criterion | Verification Method | Status |
|---|---|---|---|
| AC-001 | Executable root entry launches without arguments. Unexpected arguments and elevated identity fail before sourcing. | FR-001, VAL-001–002, VAL-004 | Pending |
| AC-002 | Two distinct versions with and without LF appear unchanged in diagnostics before display and in welcome content. Missing, unreadable, empty, multiline, NUL, CR, whitespace, tag prefixes and shell expressions fail safely. | FR-002, VAL-002 | Pending |
| AC-003 | Missing, unreadable, failed or incomplete library loading prevents display even with an inherited function. | FR-003, VAL-002 | Pending |
| AC-004 | One call identifies Stratum and version. OK returns 0. Escape, rendering error, missing Whiptail, redirected streams and invalid TERM return 1 without retry or false cancellation claims. | FR-004, VAL-002, VAL-005 | Pending |
| AC-005 | M4-only HUP, INT and TERM produce §11 statuses. Verify first signal precedence, child-only failure, no surviving processes and usable terminal. | FR-005, VAL-002, VAL-005 | Pending |
| AC-006 | Controlled bootstrap handoff preserves terminal access and observed statuses. Helper and workspace cleanup succeed. | FR-005, VAL-004 | Pending |
| AC-007 | Repeated success and recovery after failure or interruption leave inputs unchanged and require no privileged or external operations. | NFR-001–003, VAL-002–005 | Pending |
| AC-008 | Documentation matches observed behaviour, checks pass and independent review has no blocking findings. | Issue #9, VAL-001–006 | Pending |

## 13. Decision and Discovery Log

| Date | Discovery or Decision | Rationale | Impact | Approval |
|---|---|---|---|---|
| 2026-12-14 | Maintainer accepted CONTRACT-ORCHESTRATOR. | Issue #9 | Establishes version and signal semantics. | Accepted |
| 2026-12-14 | Exercise PID-directed signals separately from keyboard interruption. | Bootstrap forwards to the framework PID. | Test with a blocked dialog before completing handoff work. | Proposed |

### Review Findings

Independent implementation review pending.

## 14. Validation Evidence

Run from the repository root as an ordinary user. Record actual commands,
revision, environment, results and sanitized evidence as work proceeds.

| ID | Command or Procedure | Environment | Result | Evidence or Notes |
|---|---|---|---|---|
| VAL-001 | Run `bash -n`, `shellcheck -x -s bash` and `shfmt -ln bash -i 4 -d` per changed Bash file. Check executable mode and review privilege boundaries. | Local | Not Run | Include entry point, harness and fixture. |
| VAL-002 | `bash tests/unit/setup.sh` | Isolated local | Not Run | AC-001–005 and retries, including bounded signal tests. |
| VAL-003 | `bash tests/unit/ui.sh` | Isolated local | Not Run | Shared fixture regression. |
| VAL-004 | Run [offline bootstrap checks](../testing.md#offline-bootstrap-checks), including `sh tests/unit/bootstrap.sh`. | Isolated local | Not Run | POSIX checks, existing suite and M4 archive cases. |
| VAL-005 | Follow planned `tests/integration/setup.md` procedure in §8. | Disposable Lubuntu | Not Run | Record real terminal and retry observations. |
| VAL-006 | Check documentation and diff, obtain independent review and retest fixes. | Separate review | Not Run | Record findings in §13. |

## 15. Handoff and Remaining Work

### Current Implementation State

Proposed plan only. Baseline `b98439b` has no `setup.sh`.

### Completed Work

Contract acceptance recorded and plan registered for review.

### Outstanding Work

All four stages in §8 and evidence in §14 remain pending.

### Materially Affected Files

See §5 for planned files. Track status in [the plan register](index.md)
and implementation references in [the contract](../contracts/orchestrator.md).

### Current Blockers

Implementation awaits plan approval. No known contract blocker.

### Last Validation Outcome

No implementation validation performed.

### Recommended Next Action

Obtain maintainer approval of §§5–12 before stage 1.

## 16. Definition of Done

- [ ] Approved implementation scope satisfied
- [ ] Applicable architectural decisions respected
- [ ] Development standards followed
- [ ] Relevant tests developed alongside implementation
- [ ] Required automated validation passed
- [ ] Safe re-execution considered and tested where applicable
- [ ] Affected documentation updated
- [ ] Implementation plan updated with observed results
- [ ] Independent review completed
- [ ] Blocking review findings resolved
- [ ] Required integration testing completed
- [ ] Human approval obtained

## 17. Approval and Acceptance Record

### 17.1 Implementation Approval

| Field | Value |
|---|---|
| Status | Pending |
| Approved By | Not approved |
| Approval Date | Not approved |
| Approved Scope Reference | Not approved |
| Approval Conditions | None recorded |

Implementation must not begin until the required human approval has been obtained.

### 17.2 Approved Scope Changes

| Date | Change | Rationale | Approval |
|---|---|---|---|
| - | No approved scope changes | - | - |

### 17.3 Final Acceptance

| Field | Value |
|---|---|
| Status | Pending |
| Accepted By | Not accepted |
| Acceptance Date | Not accepted |
| Outstanding Conditions | Not evaluated |

Final acceptance remains the responsibility of the human maintainer.
