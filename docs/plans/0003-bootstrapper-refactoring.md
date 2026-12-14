# PLAN-0003: Refactor the standalone bootstrapper

## 1. Metadata

| Field | Value |
|---|---|
| Plan Identifier | PLAN-0003 |
| Status | Accepted |
| GitHub Issue | Unassigned for this follow-up |
| Milestone | M2 — Bootstrapper |
| Target Release | v0.1.0 |
| Component | [CONTRACT-BOOTSTRAP](../contracts/bootstrap.md) (Accepted) |
| Created | 2026-12-13 |
| Last Updated | 2026-12-13 |

## 2. Objective

Make package policy, archive layout and preflight checks easier to change
independently. Reduce accidental sharing of shell variables while preserving
the observable behaviour of the standalone entry point.

## 3. References

- [Bootstrap contract](../contracts/bootstrap.md), [architecture](../architecture.md) and [accepted ADRs](../adr/index.md)
- [PLAN-0002](0002-bootstrapper.md) and [issue #3](https://github.com/Sarcross/stratum/issues/3) cover the original implementation.
- [Roadmap](../roadmap.md), [development standards](../development-standards.md) §§6 and 15, [security](../security.md) and [testing](../testing.md) §9
- [Agent workflow](../workflows/agentic-development.md) and [repository instructions](../../AGENTS.md)

## 4. Current Context

At `af3c6d9`, [bootstrap.sh](../../bootstrap.sh) already separates stages,
privileged commands, signal handling and extraction. Brace functions share
variables with their callers. Several use generic names such as `count`,
`version` and `directory`. Repository refresh also parses policy records,
and archive inspection combines record parsing with inventory checks.

The [unit harness](../../tests/unit/bootstrap.sh) rewrites a disposable
script and uses a [command dispatcher](../../tests/fixtures/bootstrap-command.sh).
Some substitutions depend on exact shell expressions. A rename could silently
invalidate a simulated condition. PLAN-0002 is accepted. Its partial Lubuntu
results predate this work and [M2 checks](../../tests/integration/bootstrap.md#remaining-m2-checks)
remain open.

## 5. Scope

- [x] Protect test isolation and add regression cases alongside each change.
- [x] Organize the script by responsibility and document shared state.
- [x] Consolidate command checks, workspace creation and APT-Fast cache checks.
- [x] Separate APT acquisition, parsing, transaction validation and execution.
- [x] Separate archive listing, inventory construction and inventory validation.

Exclude changes to accepted inputs, diagnostics, package selection, supported
hosts, release layout, privilege policy or lifecycle semantics. Keep the
existing VirtualBox decisions and framework interface. Exclude new libraries,
dependencies, a generic stage runner and milestone closure.

## 6. Requirements

### 6.1 Functional Requirements

| ID | Requirement | Source |
|---|---|---|
| FR-001 | Preserve preflight order, authentication, refresh supervision, cleanup and exact exit statuses. | BOOTSTRAP-001–002, 007–009 |
| FR-002 | Install only missing packages through the same verified managers and preserve guest eligibility and re-execution. | BOOTSTRAP-003–004, 009–011 |
| FR-003 | Preserve download checks, full inspection before extraction and extracted tree verification before launch. | BOOTSTRAP-005–007 |

### 6.2 Non-Functional Requirements

| ID | Requirement | Source |
|---|---|---|
| NFR-001 | Document intentional writes to shared state and keep parser temporaries private. | Development standards §6 |
| NFR-002 | Preserve privilege, input validation, workspace and cleanup boundaries. | SEC-001–005 |
| NFR-003 | Exercise the standalone copy offline and fail before executing an incorrectly rewritten copy. | Testing §9 and §4 above |

### 6.3 Architectural Constraints

Keep one self-contained POSIX script (ADR-002–003). Preserve release and
integrity checks (ADR-004, 009–012), platform and recovery rules (ADR-005–006),
least privilege (ADR-008), and package, terminal, sudo and guest responsibilities
(ADR-013–016).

### 6.4 Compatibility Requirements

Retain the current Debian and Ubuntu checks, GNU tool assumptions, C-locale
parsers, both APT summary formats and quoted positional arguments. Preserve
interactive stdin, working directory, environment, umask and child status.
Use no Bash-only constructs or non-standard `local` declarations.

## 7. Assumptions and Open Questions

M2 and v0.1.0 follow the current roadmap. No dedicated issue was identified
in the repository. Record a follow-up issue if assigned. No contract change
or unresolved technical decision is expected. Approval is recorded in §17.1.

## 8. Implementation Approach and Progress

Run §14 offline checks before production edits and after each phase. Record
results and deviations here. Keep these changes independently reviewable.

### Phase 1 — Protect the harness and clarify ownership

- [x] Verify substitutions for command lookup, redirected paths, protected
  path traversal, simulated identity and terminal, digest, refresh interval
  and helper tracking before executing the copy. Exercise a missed
  substitution and prove that the copy never runs.
- [x] Add section headings. Group filesystem and digest utilities with
  related helpers. Document each shared value and its writer, including
  distribution identity, workspace, process IDs, interruption, stage,
  original mask and index readiness.
- [x] Use descriptive APT-Fast names such as `validate_fast_configuration`
  and `verify_fast_installation`. Update callers, comments and fixtures together.
  Use explicit authorization guards in the coordinator where equivalent.
  Keep the combined APT-Fast failure diagnostic on both failure paths.

### Phase 2 — Extract repeated checks

- [x] Share command availability checks across preflight and prerequisites.
  Retain the two tool lists, stage-specific errors and capability probes.
  Pass the user ID to `create_workspace`. Assign the workspace and identity
  in the parent as soon as acquired so partial failures reach cleanup.
- [x] Share the existing protected-path and mode checks in
  `validate_fast_cache_directory`. Move directory creation into
  `prepare_fast_cache`. Keep configuration before cache creation and
  executable publication last. Retain independent checks before use,
  including download directory metadata and leftover state.
- [x] Isolate scratch variables in pure checks such as `matches_digest`.
  Prefer descriptive prefixes in signal-sensitive paths. Avoid subshells
  around operations that need live parent state.

### Phase 3 — Separate APT policy and transaction handling

- [x] Keep source checks, update and policy capture in `refresh_indexes`.
  Pass the captured policy to `validate_package_indexes`. Pair each index
  with its own release, handle local status separately and reject incomplete
  or empty results. Only the parent sets `indexes_ready=yes` after success.
- [x] Flatten `check_candidate` using early continuation for candidate
  and source records. Require the simulated version and verify every source
  for that version. Keep parser state private across successive packages.
- [x] Keep positional filtering, the empty-list return, refresh and final
  installed-state checks in `install_missing`. Extract `validate_installation`
  for native simulation, summary and dependency checks. Pass the manager and
  unchanged package arguments to `execute_installation`. Reverify APT-Fast
  immediately before use and preserve the sanitized environment and stdin.
- [x] Cover two install batches with one refresh, a repeat with none,
  multiple indexes and candidate sources, a rejected later source, and
  successive packages with distinct versions to detect leaked parser state.

### Phase 4 — Separate archive inspection responsibilities

- [x] Keep `inspect_archive` as the subshell coordinator. Have
  `create_archive_listing` test gzip and capture the existing GNU tar
  listing, rejecting warnings and command failures.
- [x] Have `build_archive_inventory` own the read loop and root tracking.
  Separate full-record and name validation from recording explicit members
  and implied parents. Preserve type checks, normalization order and rejection
  of duplicate root entries. Avoid a pipeline that loses loop state.
- [x] Have `validate_archive_inventory` reject duplicate normalized names,
  collapse repeated implied directories, reject file/directory collisions
  and require regular root files `setup.sh` and `VERSION`. Preserve the
  expected inventory for the existing post-extraction comparison.
- [x] Test equivalent names (`./file` and `file`), duplicate roots, shared
  implied parents, explicit directories and file/parent conflicts. Assert
  rejected listings never reach extraction and valid trees reach handoff.

## 9. Dependencies

Use the existing script, harness, dispatcher and tools in [testing §9](../testing.md).
No new dependencies or contract decisions are required. Implementation approval is recorded in §17.1. Live validation requires separate
authorization and a disposable Lubuntu VM.

## 10. Security and Operational Considerations

Keep the administrative command boundary, private workspace, identity checks,
pinned digest, literal configuration validation, protected publication and
HTTPS restrictions intact. Never source external data or introduce production
test overrides. Preserve explicit command status checks and trap ownership.

### 10.1 Privileged Operations

Only simulated sudo, package changes and system file writes are in scope for
local tests. No host provisioning, privileged execution or WSL changes are
authorized.

### 10.2 External Operations

Use local fixtures for transfers and repositories. No live downloads,
GitHub writes or release publication are required for implementation.

## 11. Failure Handling and Recovery

Preserve early termination on failed validation, authorization loss and
command errors. Never launch after a failed prerequisite. Keep partial
installations recoverable, preserve existing files and reap the helper.
Retain pre-launch HUP/INT/TERM statuses 129/130/143 and exact post-launch
child status even if cleanup fails. On a regression, isolate the affected
phase and rerun its cases and the full offline suite before continuing.

## 12. Acceptance Criteria

| ID | Criterion | Verification Method | Status |
|---|---|---|---|
| AC-001 | Shared writes are documented, parser state is isolated and the script runs independently. | Diff inspection and standalone tests | Satisfied |
| AC-002 | A missed safety substitution stops the harness before script execution. | Negative harness case | Satisfied |
| AC-003 | Preflight, cache reuse, partial recovery, guest selection and authorization failures retain their outcomes. | Fixture events, diagnostics and filesystem assertions | Satisfied |
| AC-004 | Two missing-package batches refresh once, repeats skip refresh and unverified sources prevent installation. | APT event logs and phase 3 cases | Satisfied |
| AC-005 | Valid inventories match extracted trees and ambiguous members fail before extraction. | Phase 4 cases and existing hostile archives | Satisfied |
| AC-006 | Signal handling, cleanup, handoff and exit codes match the baseline. | Lifecycle tests and trap review | Satisfied |
| AC-007 | All §14 offline checks pass and applicable live results or limitations are recorded separately. | Validation record | Satisfied |

## 13. Decision and Discovery Log

| Date | Discovery or Decision | Rationale | Impact | Approval |
|---|---|---|---|---|
| 2026-12-13 | Keep cache hardening and diagnostic changes separate. | Adding a directory predicate or changing authorization errors could change observed behaviour. | Preserve existing checks and messages. | Approved |

The coordinator retains ownership of index readiness, authentication and
signals. Policy and transaction parsers run in subshells. Archive helpers
share the inspection subshell so each record can return its type and name
without a pipeline or a new shell per helper. Cache checks retain their
original predicates and the APT-Fast guard retains its combined diagnostic.

### Review Findings

Independent review against `af3c6d9` included the untracked plan and found
one non-blocking issue. No P0–P2 findings were reported.

**P3-001 (P3, resolved 2026-12-13).** The maintainer requested remediation
of a missed quoted `/opt` path in [the harness](../../tests/unit/bootstrap.sh).
The old residual scan missed both quote styles. The guard now rejects either
closing quote. Two negative cases preserve the redirected Guest Additions
glob and check that the diagnostic identifies the host predicate before
execution. Only the harness and this record changed during remediation.

## 14. Validation Evidence

| ID | Command or Procedure | Environment | Result | Evidence or Notes |
|---|---|---|---|---|
| VAL-001 | [Testing §9](../testing.md) sequence of sh and dash syntax, ShellCheck and shfmt checks on all three scripts | Ordinary user | Passed | Baseline, phases 1–4 and final harness revision on 2026-12-13 |
| VAL-002 | `sh tests/unit/bootstrap.sh` | Isolated local fixtures | Passed | Baseline and each phase passed. Pre-remediation run passed with both rewrite guards and all 69 scenarios. |
| VAL-003 | [Bootstrap integration procedure](../../tests/integration/bootstrap.md) | Disposable Lubuntu VM | Not Run | Live provisioning was outside the authorization. See the open M2 checklist in §4. |
| VAL-004 | P3-001 rerun of [testing §9](../testing.md) and `git diff --check` | Ordinary user, offline fixtures | Passed | Syntax, ShellCheck, shfmt, both quoted-path regressions and all 69 scenarios passed. |
| VAL-005 | Maintainer smoke test of the refactored bootstrapper | Lubuntu VM | Passed | On 2026-12-13 the maintainer reported that the bootstrapper worked as expected. See the [M2 follow-up record](../../tests/integration/bootstrap.md#follow-up-record). |

## 15. Handoff and Remaining Work

Implementation and offline validation are complete. The review baseline was
`af3c6d9`, including the untracked plan in the working tree.
The diff covers `bootstrap.sh`, `tests/unit/bootstrap.sh`,
`tests/fixtures/bootstrap-command.sh`, this plan and the plan register.
The validation commands and component contract are unchanged.

The final suite rejected both a missed terminal substitution and an extended
command search path. It checked missing tools, cache mode, a second unapproved
candidate source, one refresh across two transactions and distinct guest
package versions. Duplicate roots and normalized names stopped before
extraction. Both forms of shared directory inventory reached the framework.
The existing lifecycle and recovery cases passed.

The maintainer accepted the refactoring on 2026-12-13. No findings remain
open. The maintainer confirmed the smoke test passed (VAL-005). Track remaining
Lubuntu validation in the [M2 checklist](../../tests/integration/bootstrap.md#remaining-m2-checks).

## 16. Definition of Done

- [x] Approved scope, architecture, standards and acceptance criteria satisfied.
- [x] Regression and re-execution tests pass with results recorded.
- [x] Affected documentation updated.
- [ ] Complete the outstanding Lubuntu integration checks under M2 (VAL-003).
- [x] Independent review completed and blocking findings resolved.
- [x] Human acceptance recorded.

## 17. Approval and Acceptance Record

### 17.1 Implementation Approval

Approved by the maintainer on 2026-12-13 in the session request
“Approve and implement PLAN-0003”. The approved baseline is §§2, 5, 6,
8 and 12 as proposed against af3c6d9. No additional conditions.

### 17.2 Approved Scope Changes

None.

### 17.3 Final Acceptance

| Field | Value |
|---|---|
| Status | Accepted |
| Accepted By | Project maintainer, “Accept open plans” |
| Acceptance Date | 2026-12-13 |
| Outstanding Conditions | Live Lubuntu validation remains open under M2. Milestone and release acceptance are separate. |
