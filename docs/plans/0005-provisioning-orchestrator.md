# PLAN-0005: Minimal provisioning orchestrator

## 1. Metadata

| Field | Value |
|---|---|
| Plan Identifier | PLAN-0005 |
| Status | Accepted |
| GitHub Issue | [#9](https://github.com/Sarcross/stratum/issues/9) |
| Milestone | M4 — Provisioning orchestrator |
| Target Release | v0.1.0 |
| Component | `setup.sh` |
| Created | 2026-12-14 |
| Last Updated | 2026-12-16 |

The maintainer accepted this plan on 2026-12-16 on assumed validation.
The earlier handoff below is historical. [PLAN-0006](0006-simplified-bootstrap-and-setup.md)
takes over guest checks. VAL-005 was not observed here.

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

- [x] Add executable `setup.sh` and isolated tests in `tests/unit/setup.sh`.
- [x] Extend `tests/unit/bootstrap.sh` with a controlled M4 handoff and
      `tests/fixtures/ui-whiptail.sh` with controlled interruption cases.
- [x] Add `tests/integration/setup.md`, update `docs/testing.md` and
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
| AS-001 | Bootstrap provides a stable trusted root and foreground terminal. | Initialization or display fails. | Verified with controlled releases |
| AS-002 | Bash supervision can terminate the active dialog on a signal sent only to M4 while preserving terminal input. | A blocked dialog can delay bootstrap cleanup. | Verified with a pseudo-terminal and blocking double |

### 7.2 Open Questions

No outstanding contract decision. If AS-002 requires a new dependency or
a change to an accepted interface, record the evidence and seek approval
before expanding scope.

## 8. Implementation Approach

### Stage 1 — Initialization and negative tests

- [x] Start an ordinary-user harness with private release copies, a clean
      environment, restricted command lookup and cleanup on exit. Keep
      sentinel files outside the release to detect unexpected sourcing or calls.
- [x] Check invocation and effective identity first. Use explicit paths from
      the supplied release root. Require readable regular inputs. Reject
      links that redirect framework reads outside the release.
- [x] Read the first version line literally, allowing EOF without LF.
      Match three nonempty ASCII digit groups with literal dots in the C
      locale. Compare the original bytes with the validated candidate
      rendered with and without one LF using `cmp`. Check read and comparison
      errors. This catches NULs Bash may discard and extra trailing lines.
      Use a fixed format to print only the validated version to stderr.
- [x] Clear any inherited `ui_message` function, check sourcing of
      `./lib/ui.sh` and verify a function was defined. Cover a library that
      defines the function then returns failure and one that silently omits it.

### Stage 2 — Welcome, supervision and interruption

- [x] First exercise a blocking fixture in a pseudo-terminal. Signal only the
      framework PID and require completion without a keystroke. A Bash trap
      deferred during a foreground external command can leave the dialog
      waiting indefinitely.
- [x] Install HUP, INT and TERM handlers before initialization. Latch the
      first handled status and prevent further stages. Supervise a single
      Bash child that calls the library synchronously. Explicitly preserve
      terminal stdin for that child and wait for completion in M4.
- [x] Use an interruptible wait and track only the owned UI child and its
      active dialog. On interruption, stop the dialog and allow its caller
      to reap it. Recheck pending signals around launch and repeat interrupted
      waits until completion. Never signal the shared foreground group or
      leave an orphan by stopping only the wrapper. Verify ownership and
      launch/exit races before relying on the supervision mechanism.
- [x] Pass a quoted single-line title and plain welcome text containing
      the validated version. Check the call in a conditional, preserve
      stderr and map outcomes under §11. Reuse the UI fixture and
      `script` pseudo-terminal pattern from [the UI suite](../../tests/unit/ui.sh).
      Add readiness markers, bounded waits and teardown for failed tests.

### Stage 3 — Offline handoff and regression checks

- [x] Retain the existing simulated child cases. Stage the actual executable,
      version and library before the [bootstrap harness](../../tests/unit/bootstrap.sh)
      changes directory. Use a separate local archive with root-level
      `setup.sh`, `VERSION` and `lib/ui.sh` through the mocked download.
- [x] Run the verified sandbox copy under a pseudo-terminal with the
      controlled Whiptail fixture. The existing runner redirects stdout
      and expects a simulated launch marker. Use a dedicated case that
      observes fixture calls and version diagnostics instead. Keep all
      package, privilege and network doubles in force.
- [x] Exercise acknowledgement, no acknowledgement, invalid version and
      a signal sent to bootstrap during display. Compare framework and
      parent statuses using test-only observation in the sandbox copy.
      Assert helper termination and empty workspace independently of status.
      Run regressions and document repeatable commands.

### Stage 4 — Documentation, review and interactive evidence

- [x] Document the supported entry point and its limits. Link the disposable
      guest procedure and keep published-release checks in M2.
- [x] Record automated results and submit the actual diff for independent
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
For interactive display M4 also requires coreutils `stty` under §17.2.
A failed snapshot prevents display. On a nonzero exit the supervisor
attempts recovery after child shutdown and preserves the primary status.
The tests reuse util-linux `script`, GNU tar, gzip, coreutils and the
existing shell validation tools. No dependency installation is proposed.

### 9.3 Implementation Prerequisites

The maintainer approved §§5–12 on 2026-12-15. Disposable guest access is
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
| AC-001 | Executable root entry launches without arguments. Unexpected arguments and elevated identity fail before sourcing. | FR-001, VAL-001–002, VAL-004 | Satisfied |
| AC-002 | Two distinct versions with and without LF appear unchanged in diagnostics before display and in welcome content. Missing, unreadable, empty, multiline, NUL, CR, whitespace, tag prefixes and shell expressions fail safely. | FR-002, VAL-002 | Satisfied |
| AC-003 | Missing, unreadable, failed or incomplete library loading prevents display even with an inherited function. | FR-003, VAL-002 | Satisfied |
| AC-004 | One call identifies Stratum and version. OK returns 0. Escape, rendering error, missing Whiptail, redirected streams and invalid TERM return 1 without retry or false cancellation claims. | FR-004, VAL-002, VAL-005 | Pending |
| AC-005 | M4-only HUP, INT and TERM produce §11 statuses. Verify first signal precedence, child-only failure, no surviving processes and usable terminal. | FR-005, VAL-002, VAL-005 | Pending |
| AC-006 | Controlled bootstrap handoff preserves terminal access and observed statuses. Helper and workspace cleanup succeed. | FR-005, VAL-004 | Satisfied |
| AC-007 | Repeated success and recovery after failure or interruption leave inputs unchanged and require no privileged or external operations. | NFR-001–003, VAL-002–005 | Pending |
| AC-008 | Documentation matches observed behaviour, checks pass and independent review has no blocking findings. | Issue #9, VAL-001–006 | Pending |

## 13. Decision and Discovery Log

| Date | Discovery or Decision | Rationale | Impact | Approval |
|---|---|---|---|---|
| 2026-12-14 | Maintainer accepted CONTRACT-ORCHESTRATOR. | Issue #9 | Establishes version and signal semantics. | Accepted |
| 2026-12-14 | Exercise PID-directed signals separately from keyboard interruption. | Bootstrap forwards to the framework PID. | Test with a blocked dialog before completing handoff work. | Verified offline |
| 2026-12-15 | Supervise the Bash worker using Linux procfs task children and parent fields. | A foreground wait can defer Bash traps. | Preserve inherited terminal descriptors and check parentage before signalling the dialog. | Within stage 2 |
| 2026-12-15 | Send TERM first, then KILL only if the same owned dialog persists for 200 polling intervals of 10 ms. | A TERM-resistant child could block cleanup. | Verified with a resistant double. Forced termination may prevent terminal restoration. Check real terminal recovery in VAL-005. | Within stage 2 |

### Review Findings

The independent review of the working tree against `c086c54` reported
two P2 findings and no P0 or P1 findings. The maintainer requested
remediation of both on 2026-12-15. The first re-review confirmed
the F-002 fix and reproduced F-001 between fork and PID registration.
On 2026-12-15 the second independent re-review confirmed both fixes.
No blocking or non-blocking findings remained at any severity (P0–P3).

| Finding | Reproduction | Resolution |
|---|---|---|
| F-001 (P2) — post-fork launch | After the worker installed its trap, TERM sent only to M4 still allowed a dialog call. The new test failed with `dialog after post-fork interruption`. | [stop_dialog](../../setup.sh) checks worker ownership and sends TERM to the worker before polling its children. The worker can exit during startup. Bash defers the trap during a foreground call so the worker can reap the active dialog. |
| F-002 (P2) — terminal recovery | A child-only interruption left echo and canonical input disabled. The new test failed with `terminal after dirty`. | M4 saves the inherited terminal modes with `stty -g` before display. An EXIT trap restores the snapshot on nonzero exit. A failed restore is diagnosed separately. A disconnected terminal can still prevent restoration. |

### F-001 follow-up on 2026-12-15

The worker could begin display while the supervisor had latched TERM but
had yet to assign `worker=$!`. The worker now waits for an explicit
`start` message on a Bash coprocess pipe. The supervisor records the PID
and checks for interruption before sending permission. On cancellation
it stops and reaps the worker. Descriptors 3 and 4 preserve the original
input and output for the UI call. The supervisor ignores SIGPIPE during
handoff so a closing reader cannot replace the interruption status.
This uses the existing Bash runtime and keeps the UI interface unchanged.

## 14. Validation Evidence

Run from the repository root as an ordinary user. Executed VAL-001–004 on 2026-12-15 against the working tree based on
`c086c54`, WSL2 Linux x86_64, Bash 5.3.9. The first setup test run
encountered an interactive removal prompt on the unreadable library
fixture. Explicit removal of that private file and two narrowly scoped
literal-string ShellCheck annotations resolved the initial issues.
Subsequent checks passed.

After remediation on 2026-12-15, VAL-001–004 passed again on the same
baseline plus working tree changes. The [setup suite](../../tests/unit/setup.sh)
injected TERM after fork in a disposable script copy and observed 143
with no dialog call. The [fixture](../../tests/fixtures/ui-whiptail.sh)
disabled echo and canonical input on a private pseudo-terminal. Full
`stty -g` snapshots matched after child-only termination, directed HUP,
INT and TERM, and forced termination of a TERM-resistant dialog. The
baseline included a custom erase character. Missing `stty` stopped
display. In a separate in-memory PTY probe a simulated restore failure
(status 57) produced a diagnostic and preserved TERM status 143.
No real Whiptail or Lubuntu results are inferred from these checks.

After the first re-review, the new pre-registration test failed against
the previous implementation with `dialog before worker registration`.
With the pipe in place, VAL-001–004 passed on 2026-12-15. The setup
suite also passed after adding a bounded worker readiness check. The
test observed 143, no dialog invocation and no remaining worker.
Three in-memory PTY repetitions of the review's TERM signal
from worker to supervisor during delayed registration also returned 143
without a dialog. Separate PTY probes with an active double confirmed
directed and process-group HUP, INT and TERM statuses, terminal recovery
and worker and dialog termination. Simulated restore failure retained 143.

### Independent re-review on 2026-12-15

The reviewer compared all seven modified files and three untracked files
listed in §15 against `c086c54` for Issue #9. The review covered the approved
plan, applicable ADRs, contracts, security and privilege boundaries,
documentation, regression tests and validation evidence. Diff and whitespace
checks passed, including checks on the untracked files.

The reviewer independently repeated VAL-001–004 with Bash 5.3.9. Bash,
POSIX shell and Dash syntax checks, ShellCheck, shfmt and the setup, UI
and offline bootstrap suites passed. The controlled handoff confirmed
matching framework and bootstrap statuses for acknowledgement (0),
no acknowledgement (1), invalid version (1) and forwarded TERM (143).
Helper termination and workspace cleanup passed.

Additional in-memory probes used private pseudo-terminals and controlled
dialog doubles. The reviewer checked the following outcomes alongside
the regression suites.

| Check | Observed result |
|---|---|
| F-001 launch synchronization | The worker waited for `start` on the coprocess pipe. HUP, INT and TERM before PID registration returned 129, 130 and 143 respectively. No dialog ran and no worker survived. The delayed-registration regression in [the setup suite](../../tests/unit/setup.sh) passed. |
| Ownership and active display | The reviewer verified supervisor, worker and dialog parentage. Signals directed to M4 and signals sent to the process group returned the same respective statuses. Both worker and dialog exited. |
| Signal precedence and escalation | HUP followed by TERM and a late acknowledgement retained 129. A TERM-resistant dialog required forced termination. M4 returned 143 and left no worker or dialog. |
| F-002 terminal recovery | Terminal settings matched the original snapshot after child-only interruption, directed and group signals, and forced termination. Child-only failure returned 1. A simulated restore failure (57) produced a diagnostic and preserved 143. |

Supervision relies on Linux procfs and Bash coprocess behaviour. Recovery
can fail if the terminal disappears or `stty` fails. These checks used no
privileged operations or actual provisioning. Real Whiptail rendering,
keyboard input, terminal usability and retries remain for VAL-005.

### Validation summary

| ID | Command or Procedure | Environment | Result | Evidence or Notes |
|---|---|---|---|---|
| VAL-001 | Run `bash -n`, `shellcheck -x -s bash` and `shfmt -ln bash -i 4 -d` per changed Bash file. Check executable mode and review privilege boundaries. | Local | Passed | Entry point executable, Bash syntax, static analysis and formatting passed. No privileged operations observed. |
| VAL-002 | `bash tests/unit/setup.sh` | Isolated local | Passed | Version byte checks, failure cases, repeat runs, launch interruption, HUP then TERM, INT, TERM and forced dialog shutdown passed. |
| VAL-003 | `bash tests/unit/ui.sh` | Isolated local | Passed | Shared library suite passed with the extended fixture. |
| VAL-004 | Run [offline bootstrap checks](../testing.md#offline-bootstrap-checks), including `sh tests/unit/bootstrap.sh`. | Isolated local | Passed | POSIX syntax, ShellCheck, shfmt and all sandbox cases passed. Framework and parent statuses matched for OK (0), 255 (1), forwarded TERM (143) and invalid version (1). No surviving helper or workspace. |
| VAL-005 | Follow [guest](../../tests/integration/setup.md) procedure in §8. | Disposable Lubuntu | Not Run | Record real terminal and retry observations. |
| VAL-006 | Check documentation and diff, obtain independent review and retest fixes. | Separate review | Passed | Second independent re-review confirmed F-001 and F-002 resolved. VAL-001–004 passed independently. No findings remained. |

## 15. Handoff and Remaining Work

### Current Implementation State

In Review on `feature/provisioning-orchestrator`. Independent review of
the working tree against `c086c54` is complete. No production bootstrap
or UI changes.

### Completed Work

Stages 1–3, documentation and the disposable guest procedure are complete.
Independent review confirmed both fixes. See §13 for the review
history and §17.2 for the approved runtime utility.

### Outstanding Work

AC-004, AC-005, AC-007 and AC-008 await VAL-005. Final acceptance
remains with the maintainer.

### Materially Affected Files

- New files include [setup.sh](../../setup.sh), [setup tests](../../tests/unit/setup.sh)
  and the [guest procedure](../../tests/integration/setup.md).
- Modified [bootstrap tests](../../tests/unit/bootstrap.sh), [Whiptail fixture](../../tests/fixtures/ui-whiptail.sh),
  [README](../../README.md), [testing guide](../testing.md),
  [contract implementation status](../contracts/orchestrator.md), this plan
  and the [plan register](index.md).

### Current Blockers

A real terminal in a disposable Lubuntu guest
is required for VAL-005. Release publication and live M2 checks remain separate.

### Last Validation Outcome

VAL-001–004 and VAL-006 passed on 2026-12-15. See §14. No live
provisioning, real Whiptail interaction or privileged commands were run.

### Recommended Next Action

Run the [VAL-005 guest procedure](../../tests/integration/setup.md) in a
disposable Lubuntu snapshot and record the results in §14 before requesting
human acceptance.

## 16. Definition of Done

- [ ] Approved implementation scope satisfied
- [x] Applicable architectural decisions respected
- [x] Development standards followed
- [x] Relevant tests developed alongside implementation
- [x] Required automated validation passed
- [x] Safe re-execution considered and tested where applicable
- [x] Affected documentation updated
- [x] Implementation plan updated with observed results
- [x] Independent review completed
- [x] Blocking review findings resolved
- [ ] Required integration testing completed
- [ ] Human approval obtained

## 17. Approval and Acceptance Record

### 17.1 Implementation Approval

| Field | Value |
|---|---|
| Status | Approved |
| Approved By | Project maintainer |
| Approval Date | 2026-12-15 |
| Approved Scope Reference | §§5–12 at `c086c54`, approved in the implementation session |
| Approval Conditions | None recorded |

Implementation must not begin until the required human approval has been obtained.

### 17.2 Approved Scope Changes

| Date | Change | Rationale | Approval |
|---|---|---|---|
| 2026-12-15 | Require the existing coreutils `stty` command for interactive M4 display. | Save and restore terminal modes for F-002. No package installation or production bootstrap change. | Maintainer approval in remediation session |

### 17.3 Final Acceptance

Accepted by the maintainer on 2026-12-16 with outstanding validation transferred to PLAN-0006.
