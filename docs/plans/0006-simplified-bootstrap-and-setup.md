# PLAN-0006: Simplify bootstrap and setup

## 1. Metadata

| Field | Value |
|---|---|
| Plan Identifier | PLAN-0006 |
| Status | Accepted |
| GitHub Issue | Unassigned · maintainer request after independent review |
| Milestone | M2 and M4, before v0.1.0 |
| Target Release | v0.1.0 |
| Component | Bootstrap, orchestrator and supporting tests |
| Created / Last Updated | 2026-12-16 |

## 2. Objective

Make the path from a fresh Lubuntu terminal to the welcome dialog easy
to follow and edit. Keep early APT-Fast installation. A maintainer should
be able to change the prerequisite list or the welcome text without
understanding package solver output, job control or a test dispatcher.

## 3. References

- [Architecture](../architecture.md), [roadmap](../roadmap.md) and [ADR register](../adr/index.md)
- [Bootstrap](../contracts/bootstrap.md), [orchestrator](../contracts/orchestrator.md) and [UI](../contracts/ui.md) contracts
- [Dependency provenance](0002-bootstrapper.md#92-external-dependencies), [bootstrap refactor](0003-bootstrapper-refactoring.md), [UI](0004-shared-ui-library.md) and [M4 review](0005-provisioning-orchestrator.md#13-decision-and-discovery-log)
- [Development standards](../development-standards.md), [security](../security.md) and [testing](../testing.md)

## 4. Current Context

The independent review at `9b699f4` counted 865 lines of bootstrap,
142 of setup and 34 of UI. The source scanner even rejects a commented
`trusted=yes` example. Simulation and installation are separate calls.
The orchestrator coordinates a worker to meet precise interruption
guarantees. Previous tests caught both a launch race and a real loss of
terminal echo. Preserve the terminal recovery test.

The three isolated suites passed for that baseline. PLAN-0005 was
in review at that baseline, with interactive Lubuntu checks outstanding. Published release
validation is also pending. No new GitHub issue was supplied for this work.

## 5. Scope

- [x] Apply the [package policy](../adr/0017-host-package-policy.md) and [contract amendments](../contracts/simplification.md) after acceptance.
- [x] Simplify [bootstrap.sh](../../bootstrap.sh) and [setup.sh](../../setup.sh). Keep [lib/ui.sh](../../lib/ui.sh) as the sole Whiptail caller. Leave it alone if it still fits.
- [x] Reduce tests and update the current documentation alongside each change.

Exclude selection, new modules, new dependencies, distribution expansion,
publication and host configuration outside existing bootstrap duties.

## 6. Requirements

### 6.1 Functional requirements

| ID | Required outcome | Source |
|---|---|---|
| FR-1 | Start from a local standalone script. Install missing tools, establish APT-Fast early, then Whiptail and eligible VirtualBox utilities. | ADR-002, 013, 014, 016, 017 |
| FR-2 | Authenticate once, keep sudo refreshed and use it only for administrative work. | ADR-008, 015, D3 |
| FR-3 | Retrieve the latest release, inspect and extract privately, launch setup and clean up. | ADR-004, 009–012, D5 |
| FR-4 | Report the version, show one welcome message, then finish. Allow safe retries. | ADR-006, orchestrator contract |

### 6.2 Readability

Aim for **250–400 lines** in bootstrap, **40–70** in setup and **25–40**
in UI, including comments and blanks. With guest support and refresh,
expect the upper end for bootstrap. Explain material overruns in review.
Keep readable code even if it runs longer.

Use an obvious main sequence, descriptive names, ordinary loops,
explicit conditionals and short comments explaining unusual decisions.
Group editable package names, URLs and defaults by purpose. Keep the
download pin beside its URL. Avoid rotating positional arguments,
dense command chains, dynamic shell evaluation, generic dispatchers,
and moving code into new files to meet the ranges.

### 6.3 Architectural constraints

Keep ADR-001–003 and 005–006. Preserve ADR-013, 015 and 016. The new
ADR clarifies how much the host supplies. The accepted contract amendments update D3, D5 and the orchestrator signal rules.

### 6.4 Compatibility

Keep POSIX sh (Dash) for bootstrap, Bash for setup and UI, GNU tools,
no arguments, an interactive non-root user, and current Debian/Ubuntu
identity checks. Lubuntu remains the validation target. No checkout needed.

## 7. Assumptions and open questions

### 7.1 Assumptions

Administrators maintain authenticated sources and compatible system
tools. Locally managed APT-Fast must honour apt-get restrictions. A
parent-only signal may wait indefinitely for an unresponsive dialog.
Document both limits before rollout.

### 7.2 Open questions

The maintainer approved the decisions in §13. No design questions remain.

## 8. Implementation approach

### A. Establish the revised baseline

After approval, incorporate the accepted amendments. Update architecture
§§7–8 and the lifecycle diagram, security guidance on host trust and
refresh loss, roadmap M2/M4 and v0.1.0, README, development standards
and testing guide. Add a short readability rule and require a concrete
failure case for new defensive checks. Keep accepted plans as history.

Record in PLAN-0005 and the register that PLAN-0006 takes over remaining
M4 validation upon approval. Use Accepted for the prior plan per explicit maintainer approval with
a link explaining the replacement. Preserve its review evidence. Carry
forward M2 release checks. Do not mark milestones complete.

### B. Bootstrap in execution order

1. Check usage, user, terminal, platform and essential startup utilities.
   Set a trusted path, create a private workspace and register cleanup.
2. Authenticate with sudo and start one tracked refresh helper. Keep
   its timer interruptible. Use noninteractive sudo for each administrative
   operation. Remove the expired marker, repeated liveness probes and
   authorization gates around downloads, inspection and extraction.
3. Check the fixed prerequisite list with dpkg-query. Refresh indexes
   once if either package batch needs them. Use apt-get for missing
   Bash, curl, CA certificates, tar, gzip and the existing APT-Fast
   runtime tools. Keep automatic confirmation scoped to installs,
   no recommended extras, no removals and no general upgrades.
   Delete source scanning, policy inventories, simulation parsing and
   per-dependency candidate queries. Check command results and tools
   needed for the next step.
4. Look for an administrator-managed executable in /usr/local/bin or
   /usr/bin. Check trusted ownership and write permissions along the
   path and reject ambiguous installations. Reuse a valid installation
   unchanged. Otherwise install the pinned binary and defaults safely
   as described in §§9–10. Never source configuration in bootstrap.
5. Use the selected absolute APT-Fast path with a clean environment for
   missing Whiptail and eligible Ubuntu guest packages. Keep container
   exclusion, positive guest detection and the Oracle installation guard.
   Skip uncertain guests. Confirm required commands before retrieval.
6. Fetch the latest archive over verified HTTPS with bounded redirects,
   timeouts and transfer checks. Inspect a complete GNU tar listing in
   the C locale before extraction. Reject unsafe names, links, special
   entries, duplicates and file/directory collisions. Keep the existing
   preflight inventory logic if a shorter check loses coverage. Drop
   the second tree comparison where redundant. Extract as the user into
   an empty private directory without restoring ownership or privileged
   modes. Verify the handoff files.
7. Restore the caller's mask, enter the release root and run ./setup.sh
   in the foreground with inherited terminal streams. Save the result,
   leave the directory, stop and reap the helper and remove the verified
   workspace on exit. No asynchronous framework launch or PID relay.

### C. Setup and UI

Check arguments and user, read and report VERSION, load the release UI
and check its interface. Save terminal modes with stty. Call ui_message
directly once and handle its result. Restore modes on unsuccessful exit.
Use simple exit and signal traps. Remove the coprocess, permission pipe,
descriptor juggling, procfs inspection, polling and forced shutdown.
Retain real terminal recovery even if it costs a few extra lines.

### D. Reduce tests with each stage

Keep isolated command doubles and private paths. Verify isolation before
running any rewritten script. Remove scenario branches for package output
formats, simulated candidates, worker registration races and exact signal
ordering as their requirements retire. Prefer outcome checks at the
script boundary. Keep the UI suite where already effective. Combine the
manual procedures into one short checklist for the final implementation.

## 9. Dependencies

### 9.1 Internal dependencies

The release provides setup.sh, VERSION and lib/ui.sh. Bootstrap remains
self-contained. No new library or test framework.

### 9.2 External dependencies

| Dependency | Source and verification | Approval |
|---|---|---|
| sh, sudo, core utilities, APT and dpkg | Existing host tools on trusted paths | Existing baseline |
| Bash, curl, ca-certificates, tar, gzip, aria2, util-linux, findutils, grep, sed, ncurses-bin, whiptail and eligible virtualbox-guest-utils / virtualbox-guest-x11 | Host APT authentication and command results | Existing packages, policy approved under ADR-017 |
| Existing APT-Fast | Administrator-managed standard location under §8 | Approved under ADR-017 |
| New APT-Fast | [Exact upstream URL, revision and SHA-256](0002-bootstrapper.md#92-external-dependencies) already embedded in bootstrap.sh | Existing pin, no update |
| stratum.tar.gz | GitHub latest over verified HTTPS plus structural checks | ADR-009–012 |

### 9.3 Implementation prerequisites

Maintainer acceptance of ADR-017 and both contract revisions, approval
of this plan and agreement to transfer unfinished M4 validation. No
new network service or external write is needed for offline development.

## 10. Security and operational considerations

### 10.1 Privileged operations

Package updates and installation, system-wide APT-Fast publication,
cache creation and sudo refresh are runtime responsibilities only.
Execution is **not authorized** by this plan. Keep downloads, extraction
and setup unprivileged. Never store credentials or modify sudo policy.

For new installs verify the pinned download and protected staged bytes,
use fixed literal defaults and a private root-owned cache, and publish
without overwriting existing files. Install the executable last. On
retry, distinguish matching staged defaults from unrelated partial
configuration. Stop for ambiguous state. Preserve existing local choices.
Do not inherit user-selected privileged commands or downloader settings.

### 10.2 External operations

Use local fixtures for development. Live APT, upstream downloads and
GitHub retrieval belong only to separately authorized disposable guest
validation. No WSL provisioning. HTTPS and archive inspection rely on
the release publisher. They do not independently authenticate it.

## 11. Failure handling and recovery

Report the failed operation and stop dependent work. Do not bypass a
failed install, trust check or invalid release. Preserve completed installs
on subsequent errors including HTTP 404. Explain how to retry. Leave
uncertain files and package locks alone. Warn if refresh fails. Preserve
the primary result across cleanup warnings. Never treat Escape or
interruption as permission to continue.

## 12. Acceptance criteria

| ID | Observable outcome | Verification | Status |
|---|---|---|---|
| AC-1 | A reviewer can trace startup and locate package lists, defaults and welcome text directly. Record actual lengths and explain exceptions. | VAL-1 | Satisfied |
| AC-2 | Missing packages use the intended manager and restrictions. A commented source cannot veto installation. Existing APT-Fast configuration survives a retry. A bad new download is never published. | VAL-2, 4 | Satisfied |
| AC-3 | Eligible guests get utilities before retrieval. Manual Oracle installations are preserved. No repeated pre-stage sudo checks occur. | VAL-1, 2, 4 | Satisfied |
| AC-4 | Unsafe archives and failed package commands prevent launch. Successful handoff preserves ordinary status and removes owned resources. | VAL-2, 4 | Satisfied |
| AC-5 | One versioned dialog, OK succeeds, Escape and interruption stop safely, terminal remains usable. | VAL-3, 4 | Satisfied |
| AC-6 | Current guidance describes the simplified behaviour and limitations. Independent review has no unresolved blocking findings. | VAL-1, 5 | Satisfied |

AC-2 through AC-5 were accepted on the isolated results. The maintainer
transferred the remaining live portions of VAL-4 to release validation.

## 13. Decision and discovery log

On 2026-12-16 the maintainer selected host APT policy with no removals
and required dependency upgrades allowed, trust for administrator-managed
APT-Fast, periodic sudo refresh without repeated checks, early VirtualBox
support, foreground cancellation and one revised pre-release validation
cycle. The maintainer approved the plan and transferred remaining PLAN-0005 checks to this plan.

### Review findings

The baseline review identified a P2 false positive on commented APT
sources and maintainability concerns. Removing the scanner addresses
the false positive. Independent review of the working tree against
9b699f4 found no P0/P1 issues and one P2. A failed dpkg-query could
trigger unnecessary installs. Bootstrap now stops on errors other than
the missing-package status. The query_error fixture confirms no APT call.
The reviewer confirmed resolution. The review covered code and tests
while documentation was being synchronized.

## 14. Validation evidence

| ID | Procedure | Environment | Result | Evidence |
|---|---|---|---|---|
| VAL-1 | Run sh -n or bash -n as appropriate, ShellCheck, shfmt, wc -l and git diff --check. Walk through the main path and documentation. | Local | Passed | Syntax, ShellCheck, shfmt and whitespace checks passed on 2026-12-16. |
| VAL-2 | sh tests/unit/bootstrap.sh with doubles. Cover fresh and repeat runs, guest eligibility, package failure, bad digest, unsafe archive, handoff status and cleanup including helper exit. | Isolated | Passed | Final suite passed including query_error and foreground handoff. |
| VAL-3 | bash tests/unit/setup.sh and bash tests/unit/ui.sh. Cover version and library failure, OK, Escape, interrupted dialog and terminal recovery. | Private pseudo-terminal | Passed | Both suites passed including terminal recovery. |
| VAL-4 | One authorized Lubuntu checklist on final scripts. Check install, refresh and cleanup, guest tools, published handoff, OK, Escape, Ctrl+C and a safe repeat. Record any missing live evidence separately. | Lubuntu | Blocked | Maintainer reached release retrieval on 2026-12-16 and reported HTTP 404. No asset had been published. |
| VAL-5 | Independent review of actual diff, scope and validation. Resolve P0/P1 and record any approved deferrals. | Separate session | Passed | P2 resolved and independently rechecked. |

## 15. Handoff and remaining work

Implemented against 9b699f4. Bootstrap is 440 lines, setup 44 and UI
34 unchanged. The 40-line bootstrap overrun keeps explicit guest
eligibility, protected file publication and archive checks readable.
The three unit scripts now total 589 lines. The first bootstrap run
caught an overly broad test PATH rewrite that removed the launch line.
Narrowing it to the startup assignment restored the real handoff.

The maintainer accepted commit 7f0ad60. A local archive built from it
passed the controlled bootstrap handoff, setup and UI suites. See the
[v0.1.0 checklist](../../tests/integration/bootstrap.md) for the artifact
digest, remaining live checks and issue #9. No release was published.

## 16. Definition of done

- [x] Approved scope, accepted decisions and contracts reflected in code and docs.
- [x] Focused tests, static checks and repeat execution verified.
- [x] Evidence, limitations and outstanding work recorded.
- [x] Independent review and required fixes complete.
- [x] Remaining guest validation transferred to the v0.1.0 checklist by the maintainer.
- [x] Maintainer acceptance recorded.

## 17. Approval and acceptance record

### 17.1 Implementation approval

Approved by the maintainer on 2026-12-16 in the implementation session, including ADR-017, the contract amendments and transfer of M4 checks. Proceed on assumed validation. Record only observed results as passed.

### 17.2 Approved scope changes

On 2026-12-16 the maintainer accepted offline results and moved live handoff verification to release validation.

### 17.3 Final acceptance

Accepted by the maintainer on 2026-12-16. M2, M4 and v0.1.0 acceptance remain separate.
