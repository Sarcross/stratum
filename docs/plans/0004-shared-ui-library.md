# PLAN-0004: Shared user interface library

## 1. Metadata

| Field | Value |
|---|---|
| Plan Identifier | PLAN-0004 |
| Status | Accepted |
| GitHub Issue | [#6](https://github.com/Sarcross/stratum/issues/6) |
| Milestone | M3 — Shared libraries |
| Target Release | v0.1.0 |
| Component | Shared user interface library (`lib/ui.sh`) |
| Created | 2026-12-14 |
| Last Updated | 2026-12-14 |

## 2. Objective

Give M4 a single Bash function to display an informational Whiptail dialog
and report whether the user acknowledged it.

## 3. References

- [CONTRACT-UI](../contracts/ui.md), especially UI-001 through UI-005 and §§13–16
- [CONTRACT-BOOTSTRAP §8.5](../contracts/bootstrap.md#85-file-and-directory-interfaces)
- [ADR-001](../adr/0001-modular-architecture.md) and [ADR-014](../adr/0014-whiptail-terminal-interface.md)
- [Architecture §§7–8](../architecture.md) and [M3/M4 roadmap](../roadmap.md)
- [Development standards](../development-standards.md), [Security](../security.md) and [Testing](../testing.md)

## 4. Current Context

Bootstrap establishes Bash and Whiptail before launching the extracted
framework. Its offline suite exercises a simulated entry point. The existing
Whiptail fixture is a guard against invocation and cannot verify dialogs.
At baseline 352891e neither the UI library nor M4 existed. A small Bash test caller can
exercise the library without a release archive or provisioning.

## 5. Scope

- [x] Implement and document `ui_message "$title" "$message"` in `lib/ui.sh`.
- [x] Add `tests/unit/ui.sh` and a controlled `tests/fixtures/ui-whiptail.sh`.
- [x] Add `tests/integration/ui.md` and link the checks from `docs/testing.md`.
- [x] Record evidence, limitations and review outcomes here. Update the
      plan register and contract implementation references as work progresses.

Exclude bootstrap changes, `setup.sh`, welcome copy, version handling,
other dialogs, shared utilities, provisioning, packaging and publication.
M2 end-to-end validation remains separate.

## 6. Requirements

### 6.1 Functional Requirements

| ID | Requirement | Source |
|---|---|---|
| FR-001 | Source silently and repeatedly without preflight or caller state changes beyond function definitions. | UI-001 |
| FR-002 | Reject wrong arity, empty arguments, unsuitable streams, invalid terminal settings and unavailable Whiptail before display. | UI-002, UI-003 |
| FR-003 | Present one synchronous message box with both inputs preserved as data. | UI-004 |
| FR-004 | Return 0 only for acknowledgement and 1 for every other observed result. Preserve caller control and available diagnostics. | UI-005, §§13–14 |

### 6.2 Non-Functional Requirements

| ID | Requirement | Source |
|---|---|---|
| NFR-001 | Preserve shell state, avoid persistent resources and support immediate reuse after failure. | CONTRACT-UI §§12–16 |
| NFR-002 | Isolate automated checks and validate actual terminal behaviour in disposable Lubuntu. | Issue #6, Testing §13 |

### 6.3 Architectural Constraints

ADR-001 and ADR-014 place presentation in this library. M4 owns trusted
loading, content, foreground terminal selection, signals and lifecycle
decisions. Keep the standalone POSIX bootstrapper independent.

### 6.4 Compatibility Requirements

Target the Bash framework on Debian-based systems. Use existing Whiptail
and Bash builtins. Limit compatibility claims to observed environments.

## 7. Assumptions and Open Questions

### 7.1 Assumptions

| ID | Assumption | Impact if Incorrect | Status |
|---|---|---|---|
| AS-001 | Whiptail automatic sizing accommodates the intended short message. | Adjust library-owned layout within the contract if necessary. | Verified at 29 rows × 92 columns |

### 7.2 Open Questions

No open questions. The maintainer accepted CONTRACT-UI on 2026-12-14.

## 8. Implementation Approach

### Stage 1 — Sourcing and validation

- [x] Create the isolated caller and source-only tests alongside the function.
      Define only the public function at file scope. Use local state and
      leave options, traps, directory and descriptors untouched.
- [x] Check argument count before referencing positional parameters, then
      check nonempty values. Require terminal descriptors 0 and 1, reject
      unset, empty or `dumb` TERM and check for an executable Whiptail on PATH.
      Keep checks safe under nounset. Report the failing condition to stderr
      without reproducing arguments.

### Stage 2 — Presentation and result

- [x] Invoke external Whiptail once in a checked conditional. Use a title
      option with its value bound to it, a message box and the option
      terminator before positional text. Quote all values. Start with
      automatic dimensions. Real option parsing awaits stage 4.
- [x] Inherit terminal streams and stderr. Return 0 on success and 1
      otherwise. Preserve errors without guessing whether 255 means Escape
      or an internal error. Never exit the shell, install handlers, retry
      or open a fallback terminal.

### Stage 3 — Isolated automated validation

- [x] Use an unprivileged Bash harness, a private temporary directory,
      cleanup on exit and a clean child Bash environment. Expose only the
      fixture as `whiptail` via a restricted PATH. Use an absolute Bash
      interpreter for the fixture. Omit the fixture in missing-command cases.
      Never fall through to the host executable.
- [x] Use the existing util-linux `script` utility in quiet mode with child
      status propagation to supply a pseudo-terminal for positive cases.
      Run a fixed test driver, keep test data out of command strings and
      capture fixture arguments as NUL-delimited records in private files.
      Check child status and completion markers independently of terminal
      output. Keep the production terminal checks intact.
- [x] Exercise the matrix in §12. Redirect each descriptor separately inside
      the pseudo-terminal for negative cases. Run checked calls under
      errexit and nounset. Compare representative variables, options,
      traps, working directory and descriptors before and after. Verify
      stderr separately, exact invocation counts and no unexpected files.
- [x] Document and run the checks in §14 from the repository root.

### Stage 4 — Disposable Lubuntu validation and handoff

- [x] Document a repeatable procedure using a disposable VM snapshot,
      an ordinary user and existing Bash and Whiptail. Record guest version,
      terminal type, dimensions, tool versions and revision under test.
      Source the library directly in a disposable foreground Bash session.
      Check results conditionally and record the original return value.
- [x] Verify title, multiline text, option-like strings, keyboard focus,
      OK (0) and Escape (1). Repeat at reduced dimensions and record actual
      rendering or reported failure. Exercise interruption, distinguishing
      a terminated caller from a surviving caller receiving 1. Check echo,
      prompt and subsequent successful use after each recoverable case.
- [ ] Record sanitized evidence, restore the snapshot, request independent
      review and resolve blocking findings before maintainer acceptance.

## 9. Dependencies

### 9.1 Internal Dependencies

No other library, M4 implementation or published release is needed.

### 9.2 External Dependencies

Bash and Whiptail are bootstrap prerequisites. Development checks use
ShellCheck, shfmt, standard shell utilities and the locally available
util-linux `script` for tests only. No installation is planned. Report
missing tools as blockers for affected checks.

### 9.3 Implementation Prerequisites

The maintainer accepted CONTRACT-UI and approved PLAN-0004 on 2026-12-14. VM availability gates interactive validation only.

## 10. Security and Operational Considerations

Treat input as data throughout. Check literal quotes, glob characters,
command substitution text and leading hyphens without evaluating them.
Limit test writes and cleanup to run-owned private resources. Keep
production code free of test switches, stored state and background work.

### 10.1 Privileged Operations

None. Run as the invoking user. No sudo, host configuration or provisioning.

### 10.2 External Operations

No network, downloads, package changes or external writes. Use WSL for
isolated development checks and the disposable VM for real interaction.

## 11. Failure Handling and Recovery

Local failures produce a condition-specific diagnostic and no dialog.
Launch, rendering and child failures preserve available stderr and return
1 when the caller survives. Treat ambiguous outcomes as unacknowledged.
No rollback is required. Correct the condition and make a fresh call.
Report test cleanup failures separately and preserve the primary failure.

## 12. Acceptance Criteria

| ID | Criterion | Verification Method | Status |
|---|---|---|---|
| AC-001 | Two sources without a terminal or Whiptail succeed silently and preserve caller state. | FR-001, isolated Bash | Satisfied |
| AC-002 | Wrong counts, either empty value, redirected stdin or stdout, unset/empty/dumb TERM and missing or non-executable Whiptail yield 1, safe stderr and zero calls. | FR-002, isolated cases | Satisfied |
| AC-003 | One call preserves spaces, quotes, multiline text, leading hyphens and shell metacharacters without evaluating content. | FR-003, argument records and VM | Satisfied |
| AC-004 | Child 0 maps to 0. Child 1, 255, launch failure and signal termination map to 1 when Bash survives. Diagnostics survive with no false cancellation claim. | FR-004, controlled outcomes | Satisfied |
| AC-005 | Caller state survives success and failure. A later valid call succeeds without stale state or retries. | NFR-001, same-shell sequences | Satisfied |
| AC-006 | Syntax, static analysis, formatting and isolated suite pass. Library respects privilege and component boundaries. | VAL-001–003 and inspection | Satisfied |
| AC-007 | Real dialog and recovery checks in §8 pass with recorded limitations. | NFR-002, VAL-004 | Satisfied |
| AC-008 | Interface and test instructions are current. Independent review is complete and blocking findings resolved. | Documentation and review record | Satisfied |

## 13. Decision and Discovery Log

| Date | Discovery or Decision | Rationale | Impact | Approval |
|---|---|---|---|---|
| 2026-12-14 | Use a pseudo-terminal for isolated calls. | Redirected streams fail PRE-003. | Covers valid calls without bypassing terminal checks. | Approved |

### Review Findings

An independent agent reviewed the working tree against 352891e on
2026-12-14, including new files, and verified both fixes with targeted
pseudo-terminal probes and static checks. No blocking findings remain.

| Severity | Finding | Resolution |
|---|---|---|
| P2 | A readonly caller variable named `ui_whiptail` could terminate Bash on assignment. | Keep the executable path in a function positional parameter. The suite exercises the collision. |
| P3 | Command substitution could hide changes to errexit in the state comparison. | Capture caller flags before entering the substitution. |

The reviewer also checked the VM procedure.

## 14. Validation Evidence

Run VAL-001 and VAL-002 for each of `lib/ui.sh`, `tests/unit/ui.sh` and
`tests/fixtures/ui-whiptail.sh`. Record results using [Testing](../testing.md).

| ID | Command or Procedure | Environment | Result | Evidence or Notes |
|---|---|---|---|---|
| VAL-001 | `bash -n "$file"` and `shellcheck -s bash "$file"` | WSL2 | Passed | Bash 5.3.9 and ShellCheck 0.11.0, all three files |
| VAL-002 | `shfmt -ln bash -i 4 -d "$file"` | WSL2 | Passed | shfmt 3.12.0, all three files |
| VAL-003 | `bash tests/unit/ui.sh` | WSL2, unprivileged pseudo-terminal | Passed | UI tests passed. Argument records verified the data supplied to the double. |
| VAL-004a | Normal-size dialog and acknowledgement | Guest terminal | Passed | Maintainer screenshots, AC-003 and normal-size portion of AC-007 |
| VAL-004b | Escape | Guest terminal | Passed | Maintainer observed return 1. |
| VAL-004c | Whiptail child interruption and recovery | Guest terminal | Passed | Maintainer reported that the targeted SIGTERM procedure passed. |
| VAL-004d | Reduced terminal size and recovery after restoring dimensions | Guest terminal | Passed | Maintainer confirmed the reduced-size check and successful acknowledgement after restoring the original dimensions. |

### VAL-004 guest evidence received 2026-12-14

Bash 5.3.9(1)-release, Whiptail (newt) 0.52.25, `TERM=xterm-256color`,
29 rows × 92 columns. Sourcing was silent. One automatically sized dialog
showed the literal title `--help`, the literal first line `--yesno "quoted" * $HOME`
and a separate second line. The single OK button had focus. The call
returned 0, the prompt returned and `stty -g` matched the initial settings.
The maintainer also reported that Escape returned 1. Neither Ctrl+C nor
Ctrl+D interrupted the dialog. No child termination or function return
was established by those keystrokes. The maintainer subsequently confirmed the
separate child interruption check passed (VAL-004c).

The maintainer reported VAL-004d passed, including OK returning 0 after
restoring the original size. The reduced dimensions and whether the smaller
dialog rendered or failed in a controlled way were not reported.

## 15. Handoff and Remaining Work

All eight acceptance criteria are satisfied. Independent review and the
functional guest checks are complete. The guest release, terminal application,
tested file revision and snapshot restoration remain unconfirmed. Record
these details when available. The maintainer accepted PLAN-0004 on 2026-12-14.

## 16. Definition of Done

- [x] Approved scope, contract, architectural constraints and standards satisfied.
- [x] Library and tests developed together. All §12 criteria verified.
- [x] Automated, repeat-use and VM evidence recorded with limitations.
- [x] Documentation, plan status and review resolutions current.
- [x] Independent review complete and blocking findings resolved.
- [x] Maintainer grants final acceptance.

## 17. Approval and Acceptance Record

### 17.1 Implementation Approval

| Field | Value |
|---|---|
| Status | Approved |
| Approved By | Project maintainer |
| Approval Date | 2026-12-14 |
| Approved Scope Reference | PLAN-0004 §§2, 5, 6, 8 and 12 as proposed |
| Approval Conditions | None recorded |

### 17.2 Approved Scope Changes

None.

### 17.3 Final Acceptance

| Field | Value |
|---|---|
| Status | Accepted |
| Accepted By | Project maintainer |
| Acceptance Date | 2026-12-14 |
| Outstanding Conditions | None. Evidence limitations are recorded in §§14–15. |
