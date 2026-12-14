# PLAN-0002: Standalone POSIX-compatible bootstrapper

## 1. Metadata

| Field | Value |
|---|---|
| Plan Identifier | PLAN-0002 |
| Status | Accepted |
| GitHub Issue | [#3](https://github.com/Sarcross/stratum/issues/3) |
| Milestone | M2 — Bootstrapper |
| Target Release | v0.1.0 |
| Component | [CONTRACT-BOOTSTRAP](../contracts/bootstrap.md) (Accepted) |
| Created | 2026-12-12 |
| Last Updated | 2026-12-13 |

## 2. Objective

Enable an interactive user on a minimal Debian-based host to run a single
POSIX script, prepare the host, launch the latest validated Stratum release
and recover predictably from failure. Demonstrate the lifecycle on Lubuntu.

## 3. References

- [Issue #3](https://github.com/Sarcross/stratum/issues/3), [contract](../contracts/bootstrap.md), [roadmap](../roadmap.md) and [architecture](../architecture.md) §§6–7, 13–16
- [Accepted ADRs](../adr/index.md), particularly [APT-Fast](../adr/0013-apt-fast-package-acquisition.md), [integrity](../adr/0009-release-integrity.md) and [sudo](../adr/0015-sudo-authorization-lifecycle.md)
- [Standards](../development-standards.md), [security](../security.md), [testing](../testing.md) and [workflow](../workflows/agentic-development.md)
- [APT authentication](https://manpages.debian.org/stable/apt/apt-secure.8.en.html), [apt-get](https://manpages.debian.org/stable/apt/apt-get.8.en.html), [sudo](https://manpages.debian.org/stable/sudo/sudo.8.en.html) and [curl](https://curl.se/docs/manpage.html)
- [Upstream installation alternatives](https://github.com/ilikenwf/apt-fast#installation) and [candidate executable](https://github.com/ilikenwf/apt-fast/blob/1f55b476b568f8589df8c040c2c1afd4a2384c4f/apt-fast)

## 4. Current Context

The maintainer accepted the bootstrap implementation at `f95fa31` on
2026-12-13. The initial repository had no executable entry point or shell
test harness. The standalone bootstrapper and isolated tests are now
implemented. The [M2 follow-up](../../tests/integration/bootstrap.md#remaining-m2-checks)
owns the remaining live checks under the scope decision in §17.2.

## 5. Scope

- [x] Implement standalone `bootstrap.sh` and the dependency and release policies below.
- [x] Add shell tests under `tests/unit/`, controlled data and archive builders under `tests/fixtures/`, and a disposable VM procedure under `tests/integration/`.
- [x] Document invocation, persistent changes, trust limits, recovery and verified compatibility in `README.md` and validation commands in `docs/testing.md`.
- [x] Maintain this plan, the plan register and the contract's implementation references and status as work proceeds.
- [x] Apply the approved §17.2 extension for automatic package confirmation and Ubuntu VirtualBox integration before retrieval.

Exclude production `setup.sh`, dialog implementation, shared libraries,
modules, general upgrades, release publication, CI infrastructure, version
selection, signed Stratum releases and certification of other platforms.
Do not change accepted behaviour or claim M2 completion.

## 6. Requirements

### 6.1 Functional Requirements

| ID | Requirement | Source |
|---|---|---|
| FR-001 | Validate invocation and host before authentication or mutation. | BOOTSTRAP-001, D1 |
| FR-002 | Own sudo refresh through framework completion and distinguish loss before and after launch. | BOOTSTRAP-002, D3 |
| FR-003 | Establish authenticated prerequisites, configured APT-Fast and Whiptail safely on fresh and existing systems. | BOOTSTRAP-003–004, 009, D4 |
| FR-006 | Install verified packages without prompts and prepare detected Ubuntu VirtualBox guests before retrieval. | BOOTSTRAP-010–011, ADR-016 |
| FR-004 | Retrieve the latest asset and prove archive and handoff safety before launch. | BOOTSTRAP-005–006, D2 |
| FR-005 | Supervise one launch, release owned resources and preserve the primary result. | BOOTSTRAP-007–008, D5 |

### 6.2 Non-Functional Requirements

| ID | Requirement | Source |
|---|---|---|
| NFR-001 | Maintain one self-contained, readable POSIX script with explicit checks and stage-specific stderr diagnostics. | ADR-002–003, standards |
| NFR-002 | Enforce least privilege, protect secrets and validate external inputs and resource ownership. | SEC-001–005 |
| NFR-003 | Demonstrate safe retries, isolated automated coverage and independent review. | ADR-006, Issue #3 |

### 6.3 Architectural Constraints

ADR-001–006 and ADR-008–016 apply. Only targeted administrative calls
use sudo. GitHub's latest release and structural validation are the Stratum
trust boundary. The separate APT-Fast pin below applies to privileged
third-party software. Framework selection and orchestration stay outside M2.

### 6.4 Compatibility Requirements

Use `#!/bin/sh` with POSIX syntax, no Bash features, non-standard local
declarations or reliance on pipefail. Support GNU userland capabilities
on the validated target. Check capabilities before use. Require no Git,
development runtime, GitHub credentials, checkout or test tools at startup.
Record the exact VM release, architecture, shell and tool versions tested.

## 7. Assumptions and Open Questions

### 7.1 Assumptions

| ID | Assumption | Impact if Incorrect | Status |
|---|---|---|---|
| AS-001 | The target's authenticated distribution repositories provide §9.2 packages and its sudo policy permits refresh. | Report the failed capability and stop as specified by D3. | Package acquisition observed. Long-running refresh still needs VM evidence. |
| AS-002 | The target archive tools can expose effective paths and types unambiguously. | Block extraction and revisit the approach if the fixture tests cannot establish this. | GNU tar fixtures passed (VAL-022). Published archive pending. |
| AS-003 | M4 and the published artifact will implement D2. | Final end-to-end acceptance remains blocked. | External dependency |

### 7.2 Open Questions

| ID | Question | Impact | Resolution |
|---|---|---|---|
| OQ-001 | Approve the host baseline and authenticated distribution packages in §9.2, including the proposed development tools? | Defines allowed sources and verification for everything except APT-Fast and the Stratum release. | Accepted by maintainer on 2026-12-12 |
| OQ-002 | Approve the exact upstream APT-Fast revision, SHA-256, manual installation and update policy in §9.2? | Introduces a system executable outside package management. | Accepted by maintainer on 2026-12-12 |
| OQ-003 | Approve the restricted configuration, private paths and reuse rules in §8.3 given upstream shell evaluation? | Determines whether this candidate can be used under the security policy. | Accepted by maintainer on 2026-12-12 |

All three decisions are accepted. Implementation approval is recorded in §17.1. Security requirements still apply. If a constrained configuration cannot meet
[security §9.2](../security.md), stop affected work and revise the proposal.
D1–D5 are already accepted. VM execution needs separate authorization
when the target is identified.

## 8. Implementation Approach

### 8.1 Entry and lifecycle

Keep helpers private to the executable. Use one coordinating function,
explicit stage results and a single idempotent cleanup path. Reject arguments,
root, absent terminal and unsupported distribution identity or release.
Read selected os-release fields as data. Check startup commands, permissions
and private storage. Set restrictive permissions for temporary files, install
traps before resource acquisition and create a fresh private directory with
a recorded identity. Keep caller paths independent of the working directory.

### 8.2 Authorization and package preparation

Authenticate interactively with `sudo -v`. Start a tracked helper with
an initial non-interactive check and periodic `sudo -n -v` (initial interval
60 seconds). Keep credentials out of logs. Detect helper death and refresh
failure via a private status channel. Check before each dependent stage and
immediately before launch. During provisioning the helper reports loss to
stderr immediately and exits. Preserve foreground terminal access and D3.

Inventory installed package state and commands. When installation is needed,
refresh once with native apt-get, treating partial index failures as errors.
Require authenticated distribution candidates, inspect the transaction for
unexpected removals or upgrades and install only missing prerequisites and
their required dependencies. Verify resulting capabilities. Establish
APT-Fast before installing missing Whiptail through it where supported.
Never retry a trust failure with weaker checks.

Under §17.2, restrict automatic confirmation and noninteractive debconf
to the checked install command. Supply no terminal input to installers.
After excluding containers, use the systemd VM identifier or VirtualBox
DMI product name on Ubuntu. Skip ambiguous manual installations. Include
missing guest packages alongside Whiptail. A 404 for the latest asset
must explain the release prerequisite and retain package changes.

### 8.3 APT-Fast installation and compatibility

Upstream reads shell configuration from `/usr/local/etc/apt-fast.conf` or
`/etc/apt-fast.conf`, permits environment overrides and evaluates the downloader.
Its default lock and list paths use shared temporary storage. Treat configuration
as part of the privileged code boundary.

- Inspect both configuration locations, executable resolution, package ownership,
  path components and permissions before changes. Reject links, shadowing,
  unsafe ownership, unknown executable hashes or ambiguous configurations.
  Reuse a verified equivalent installation. Never replace a conflicting one.
- For a new install generate only fixed, literal assignments in a root-owned
  `/etc/apt-fast.conf`. Select apt-get, upstream aria2c, three concurrent files,
  two connections per server and two splits. Use a dedicated root-only
  directory under `/var/cache/apt-fast-stratum/` for lock, list and a separate
  empty download subdirectory. Never repurpose an existing unrelated directory.
- Validate existing files as data against a narrow grammar of known keys,
  bounded integers and fixed paths. Reject additional commands, expansions,
  duplicate keys and arbitrary downloader overrides. Preserve compatible values.
  The bootstrapper never sources configuration. Upstream may consume only
  validated, protected assignments. Use a clean privileged environment,
  trusted command paths and no inherited downloader or shell overrides.
- Fetch and verify as in §9.2. Stage with non-executable permissions in a
  root-controlled destination, recheck the staged bytes before publication and
  use no-clobber installation into `/usr/local/bin/apt-fast` with mode 0755.
  Publish validated configuration before the executable. Track partial state,
  revalidate on retry and remove only known staging files. Verify actual resolved
  binary and protected configuration again before use.
- Prove in the VM that download checks and native APT authentication remain
  effective, temporary state stays confined and normal operation survives
  re-execution. Do not proceed with an incompatible or unverified installation.

### 8.4 Release and framework handoff

Use curl with default configuration disabled, verified certificates, HTTPS
only for initial and redirected requests, bounded transfers and explicit
final HTTP success and transfer checks. Download privately to a partial
file. Use only the [contract endpoint](../contracts/bootstrap.md#85-file-and-directory-interfaces).
Reject partial files and validate gzip integrity before archive inspection.

Use a consistent GNU tar interpretation for listing and extraction. Clear
ambient tool options, fix the inspection locale and use unambiguous escaped
name and type records. Check listing status separately. Examine effective
names including long-name and extended headers before writing any member.
Reject ambiguous encodings, absolute or parent paths, normalized duplicates,
ancestor collisions in either order, links and special types. Reject any
listing transformation that hides unsafe input. Verify against actual tar
fixtures before enabling extraction.

Extract without sudo into an empty private subdirectory, without archive
ownership or privileged modes. Check the extracted tree against the approved
inventory. Require root-level regular readable `VERSION` and executable,
readable regular `setup.sh`. Run the latter once without arguments from
the extracted root as the caller with terminal input preserved.

### 8.5 Supervision and cleanup

Track child and helper separately. Forward supported signals to the active
framework, distinguish interrupted waits from child termination and reap
before removing its workspace. Stop and reap the refresh helper and any
sleep it owns. Verify directory identity before cleanup. Preserve persistent
logs and installed state. Apply §11 even if one cleanup action fails.

### 8.6 Implementation stages and progress

| Stage | Deliverable and tests developed together | Status |
|---|---|---|
| 1 | Isolated runner, command doubles, startup, traps and workspace ownership | Implemented, offline checks passed |
| 2 | Authorization supervision, signal handling and simulated child lifecycle | Implemented, offline checks passed |
| 3 | Package inventory, dependency verification, APT-Fast configuration and retry tests | Implemented, offline checks passed |
| 4 | HTTPS acquisition, real archive fixtures, handoff and full simulated lifecycle | Implemented, offline checks passed |
| 5 | Static checks, documentation, authorized VM recovery and release demonstration, independent review | Implementation and review complete. Remaining live evidence transferred to M2 (§17.2). |

## 9. Dependencies

### 9.1 Internal Dependencies

| Dependency | Purpose | Availability |
|---|---|---|
| Accepted CONTRACT-BOOTSTRAP | Behaviour and D1–D5 | Available |
| M4 entry point and welcome dialog | Live handoff | Pending, use fixtures initially |
| D2-compatible published GitHub asset | End-to-end proof | Pending, manual publication permitted separately |

### 9.2 External Dependencies

The maintainer accepted the dependency sources and verification policies
on 2026-12-12. Privileged execution requires separate authorization.

| Dependency | Purpose | Source and verification | Approval |
|---|---|---|---|
| /bin/sh, coreutils including mktemp and sha256sum, sudo, apt, dpkg, basic text tools | Startup, identity, integrity and package state | Existing target OS. Check trusted paths, executable capabilities, installed package state and private storage. Stop if missing. | Accepted under OQ-001 |
| bash, curl, ca-certificates, tar, gzip | Handoff, HTTPS and archive handling | Native distribution APT policy below. Verify commands, TLS trust store and required options. | Accepted under OQ-001 |
| aria2, util-linux (flock), findutils, grep, sed, ncurses-bin (tput) | APT-Fast runtime | Same native policy. Check command presence and aria2c SHA-256 support. | Accepted under OQ-001 |
| whiptail | Interactive framework | Same native policy via verified APT-Fast where supported. Check installed command and VM dialog. | Accepted under OQ-001 |
| virtualbox-guest-utils, virtualbox-guest-x11 | Detected Ubuntu VirtualBox guests only | [Ubuntu distribution packages](https://packages.ubuntu.com/source/resolute/virtualbox) via the same verified APT-Fast policy. Check package status, VBoxClient and VBoxControl. Use existing systemd-detect-virt and DMI for detection. | Maintainer approval §17.2 |
| apt-fast | Accelerated acquisition | Exact upstream file and digest below, protected configuration per §8.3. | Accepted under OQ-002 and OQ-003 |
| stratum.tar.gz | Framework | GitHub latest over verified HTTPS, structural validation per §8.4. | Accepted D2 and ADR-009–012 |
| Dash, Bash, ShellCheck, shfmt | Development only, shell harness and static checks | Existing trusted development tools or separately authorized authenticated distribution packages. Record versions. No Bats dependency proposed. | Accepted under OQ-001 |

**Native package policy.** Use existing compatible distribution repositories
and system archive keyrings. Require signed Release metadata, authenticated
indexes and package hashes through APT. Check candidate origin and reject
unapproved sources, trust bypasses, missing candidates and failed verification.
Do not add repositories, import keys, change APT policy or install across
distribution suites. Recheck installed status and required commands.
Package names and availability must be confirmed on the selected VM.

**Approved APT-Fast source.** Use the [commit-specific raw executable](https://raw.githubusercontent.com/ilikenwf/apt-fast/1f55b476b568f8589df8c040c2c1afd4a2384c4f/apt-fast).
Embed the reviewed URL and expected SHA-256 in the standalone script.

| Field | Observed value |
|---|---|
| Git commit | `1f55b476b568f8589df8c040c2c1afd4a2384c4f` |
| File | `apt-fast`, 23,941 bytes |
| SHA-256 | `4df71b8bba3d2553e3450833f6626560d5c5022e5866a6816b53f131c99904b2` |

Use §8.4 transport checks and compare exact bytes by SHA-256 before
installation and after staging. A mismatch stops the run. Never obtain
the expected digest at runtime or execute an installer from the network.
Both observations in VAL-001 rely on GitHub. This is an approved content
pin. Publisher identity and a full code audit remain unverified.
Review the upstream file before approving privileged use. Future revisions
require review, a new approved pin and documented migration. No automatic
upgrades or silent overwrites of an older installation.

**Alternatives considered.** A distribution package would simplify updates
if a suitable authenticated candidate is established for the target.
Availability is unconfirmed. The upstream Ubuntu PPA adds a repository
trust decision and requires matching suite support and verified signing
identity. Neither that PPA nor a moving branch is an approved fallback.
The manual pin avoids repository changes at the cost of update ownership.

### 9.3 Implementation Prerequisites

The issue, contract and dependency decisions are established. See §17.1 for approval. Resolve any conflict with security policy before
proceeding. VM access and publication prerequisites apply to live validation.

## 10. Security and Operational Considerations

Keep production paths independent of test substitutions. Validate external
data without eval or sourcing, quote arguments, avoid leaking credentials
or authenticated URLs and keep downloaded code unprivileged except for
the separately verified system tool. Never rely on cached sudo alone.

### 10.1 Privileged Operations

| Operation | Reason | Execution Authorization |
|---|---|---|
| sudo validation and refresh | Temporary authorization | Not authorized |
| Index and package changes | Establish system dependencies | Not authorized |
| Protected APT-Fast staging, configuration, directories and installation | Persist trusted tool | Not authorized |

Implementation approval permits writing code and running isolated tests.
Real privileged operations, provisioning and system changes require explicit
authorization on an identified disposable VM. Never provision WSL.

### 10.2 External Operations

Unit and functional tests must run offline. Use an isolated command allowlist
and fixtures with no fallback to real sudo, network, system package tools
or host destinations. An authorized live run contacts distribution mirrors,
GitHub and permitted HTTPS asset redirects. Publishing and remote writes
remain outside scope.

## 11. Failure Handling and Recovery

- Fail closed on invalid input, failed authorization, missing tools, package
  failures, digest mismatch, conflicting configuration or unsafe archives.
  Report the failing stage to stderr. Do not launch after failure.
- Before launch, refresh loss stops progression after active operations
  settle. During provisioning warn immediately and wait for the child.
- Return 1 for pre-launch failure or cancellation and 129, 130 or 143 for
  pre-launch HUP, INT or TERM. After launch preserve the observed child
  result even on interruption or cleanup failure.
- Report cleanup errors separately and continue safe cleanup. On retry
  inspect actual state, use fresh temporary storage and never remove stale
  resources of uncertain ownership. Report manual repair needs. No automatic
  rollback of completed packages or guarantee after power loss or SIGKILL.

## 12. Acceptance Criteria

The table records the evidence available at implementation acceptance.
Under §17.2, pending and blocked checks remain required for M2. Their
[follow-up checklist](../../tests/integration/bootstrap.md#remaining-m2-checks)
preserves the original criterion identifiers.

| ID | Criterion | Verification Method | Status |
|---|---|---|---|
| AC-001 | Standalone invocation works outside the checkout and rejects invalid hosts, users, terminals and arguments before changes (FR-001). | Dash and sh fixtures with ordered call trace | Satisfied |
| AC-002 | Authentication denial, helper loss on both sides of launch and normal completion obey D3 without background prompts or leaked processes (FR-002). | Isolated denial, refresh loss and helper checks passed. Live process evidence remains with M2. | Pending |
| AC-003 | Missing dependencies are established in order. Trust failures and altered bytes stop use. Native APT is preserved (FR-003). | VM installs and offline rejection tests passed. Confirm native APT and repository state in M2. | Pending |
| AC-004 | Compatible state survives retries. Conflicting files, injected settings and partial failures cause no overwrite or duplicate configuration (D4). | Fixture comparisons, retry and clean package audit passed. Capture configuration comparisons in M2. | Pending |
| AC-005 | HTTPS-only latest retrieval rejects TLS errors, downgrade redirects, HTTP failures and truncation (FR-004). | Curl flag assertions and simulated transfer failures (VAL-022), live 404 (VAL-014). | Satisfied |
| AC-006 | Unsafe archives and invalid handoffs never run. No writes escape the workspace (FR-004). | Real GNU tar fixtures and extraction sentinel checks (VAL-022). | Satisfied |
| AC-007 | Valid handoff runs once as caller with terminal access. Status, signals, cancellation and cleanup follow D5 (FR-005). | Isolated child, signal and cleanup checks passed. Live terminal and status evidence remains with M2. | Pending |
| AC-008 | Syntax, static analysis, formatting and offline tests pass (NFR-001–003). | sh -n, dash -n, shellcheck -s sh and shfmt -ln posix -i 4 -d on bootstrap.sh, appropriate checks for tests and shell runner | Satisfied |
| AC-009 | Actual package acquisition, sudo lifecycle and safe retries succeed on disposable Lubuntu. | Interrupts and retries observed (VAL-015–016). Verify exit status, helper and workspace cleanup, and configuration preservation. | Pending |
| AC-010 | Latest published artifact launches the minimal welcome dialog and returns cleanly. | Live VM run with version, status and cleanup evidence | Blocked |
| AC-011 | Documentation reflects observed limits, independent review completed, blocking findings resolved and maintainer accepts. | Independent review in §13, documentation checks and maintainer acceptance in §17.3. | Satisfied |
| AC-012 | No package confirmation prompts. Detected Ubuntu VirtualBox guests receive guest utilities before release download. Other hosts are unaffected (FR-006). | VM installation and working clipboard and file transfers reported (VAL-012, VAL-017). Other hosts covered by isolated tests (VAL-011). | Satisfied |

## 13. Decision and Discovery Log

| Date | Discovery or Decision | Rationale | Impact | Approval |
|---|---|---|---|---|
| 2026-12-12 | Contract D1–D5 accepted | Issue #3 baseline | Preserve behaviour | Accepted |
| 2026-12-12 | Upstream sources configuration and permits environment overrides. Default lock/list paths use /tmp. | Candidate lines 70–100, 119–145, 180–200, 242 and 643 | Require §8.3 restrictions and validation | Accepted under OQ-003 |
| 2026-12-12 | Prefer a fixed executable over a new PPA | Limit new repository trust | Manual update responsibility | Accepted under OQ-002 |
| 2026-12-12 | Accept host prerequisites, authenticated distribution sources and development tools | Preserve native APT trust | Apply §9.2 source checks | Accepted under OQ-001 |
| 2026-12-12 | Implement stages 1–4 with conservative GNU archive and host checks | Reject ambiguous names and unsupported policy layouts | Limit initial targets to Ubuntu and Debian IDs with release codenames and standard paths. Archive names use ASCII letters, digits, dot, slash, underscore, plus and hyphen. | Within D1–D2 |
| 2026-12-12 | Stop on unexpected APT-Fast cache contents | Avoid deleting files of uncertain origin | Interrupted downloads may need manual resolution. | Within D4 |
| 2026-12-12 | Refactor for intermediate shell readers and document every function | Maintainer request | Simplify control flow in the script and tests and update development standards §15. No contract changes. | Requested by maintainer |
| 2026-12-12 | VM stopped after APT index refresh at the dependency simulation check | The original fixture and parser assumed a comma after the removal count. [APT source](https://github.com/Debian/apt/blob/main/apt-private/private-output.cc#L896-L908) also shows traditional and labeled forms. The VM summary was unavailable. | Recognize complete safe summaries, retain transaction checks and display rejected counts. Confirm on the VM. | Within FR-003 |

### Review Findings

Independent agent review against c26b5ac on 2026-12-12 identified the
following issues in the initial working tree. Line numbers refer to that
revision. Corrections passed local regression checks. The independent reviewer
rechecked all five findings on 2026-12-12 and confirmed resolution with
no remaining P0 or P1 findings. The reviewer reran syntax, ShellCheck,
shfmt and Git whitespace checks and inspected the fixtures and results.
The implementing agent ran the functional suite.

| Severity | Finding | Correction |
|---|---|---|
| P1 | bootstrap.sh 271–285 could miss inaccessible configuration | Check shadow directory permissions, traversal and links before reuse. |
| P1 | bootstrap.sh 128–133 inherited curl trust overrides | Clear CA overrides and bind the protected system bundle. |
| P1 | bootstrap.sh 141–183 allowed incomplete index metadata | Check standard source paths, pair indexes with releases and match simulated dependency versions to package policy. |
| P2 | bootstrap.sh 136–138 treated held packages as missing | Recognize held, correctly installed packages. |
| P2 | tests/unit/bootstrap.sh 137–144 checked a misplaced sentinel | Place the sentinel beside the extraction root and verify it during cleanup. Exercise workspace substitution. |

A second independent review of the readability changes found no production
regressions. One P2 finding concerned the simulated removal command. It now
checks the exact flags, operand count and target against the expected
workspace or staging filename. Two P3 findings concerned missing details in
comments. The comments now explain the unsafe-setting diagnostic argument
and the test runner's change of working directory. The independent reviewer confirmed all three fixes.

Independent review of the simulation parser change against 8c2dccd found no
blocking issues. The suggested positive comma-format fixture now checks that
the simulated installer was reached.

The independent reviewer rechecked the §17.2 extension against 08579de.
Resolved P1 container misidentification and P2 inaccessible /opt and
fixture coverage findings. See VAL-012–013 for subsequent VM observations.

## 14. Validation Evidence

| ID | Command or Procedure | Environment | Result | Evidence or Notes |
|---|---|---|---|---|
| VAL-001 | Hash raw file and decoded GitHub Contents API response at fixed commit | Read-only planning research | Passed | Both produced §9.2 size and SHA-256. No downloaded code executed. |
| VAL-002 | Inspect repository, contract and available commands | Development workspace | Passed | §4 records gaps. |
| VAL-003 | sh -n, dash -n, ShellCheck 0.11.0 and shfmt 3.12.0 (POSIX, four spaces) on all three scripts | Development workspace | Passed | Initial lint findings corrected. |
| VAL-005 | Initial regression fixture setup | Isolated development | Failed | A malformed sed insertion attempted to create /outside. Permission denied, absence verified. Replaced with sandbox-only mktemp double. |
| VAL-006 | sh tests/unit/bootstrap.sh | Offline, Dash and /bin/sh, GNU tar 1.35 | Passed | 48 scenarios including helper termination, signals, held packages, source failures, malicious archives and substituted workspace. No actual sudo, package changes or network. |
| VAL-004 | AC-009–010 | Disposable Lubuntu | Blocked | Target and execution authorization pending. M4 and published asset needed for AC-010. |
| VAL-007 | Post-refactor function comment audit, syntax, ShellCheck, shfmt, offline tests and Git whitespace checks | Development workspace | Passed | 46 documented functions across three scripts. All 48 bootstrap scenarios and two additional cleanup guard assertions passed. |
| VAL-008 | Maintainer screenshot of dependency stage | VM with Ubuntu resolute indexes | Failed | APT refreshed successfully, then bootstrap stopped before package installation. Actual upgrade and removal counts unknown. |
| VAL-009 | Shell syntax, ShellCheck, shfmt and sh tests/unit/bootstrap.sh | Isolated development | Passed | All 52 cases passed, covering both APT formats, comma compatibility, real change counts in simulated summaries, missing and duplicate summaries. VM retry pending. |
| VAL-010 | Maintainer screenshot on Ubuntu resolute | Guest VM | Failed | Index refresh and aria2 installation succeeded after a confirmation prompt. Release retrieval returned 404. GitHub API reported no published release. |
| VAL-011 | Syntax, ShellCheck, shfmt and sh tests/unit/bootstrap.sh | Isolated development | Passed | 61 scenarios. Install flags, guest detection, conflicting installs, missing client, partial state, rerun and 404 diagnostics covered. |
| VAL-012 | Maintainer installation screenshot and resize check, 2026-12-13 | Lubuntu VirtualBox guest | Passed | Ubuntu configured virtualbox-guest-utils and virtualbox-guest-x11 7.2.6-dfsg-4 before the release 404. After reboot and enabling Auto-resize Guest Display, the desktop resized successfully. |
| VAL-013 | Maintainer reran ./bootstrap.sh after reboot, 2026-12-13 | Same guest | Passed | After sudo authentication the script recognized VirtualBox and reached release retrieval without visible APT updates, installs or package prompts. This verifies reuse through the dependency stage on this guest. |
| VAL-014 | Latest release retrieval on retry | Same guest | Blocked | GitHub returned HTTP 404 for stratum.tar.gz. The script reported the missing asset and returned to the shell. Framework launch and exit status were not verified. |
| VAL-015 | Maintainer Ctrl+C tests during index refresh, after downloads and at guest detection, 2026-12-13 | Lubuntu VirtualBox guest | Passed | Each shown interruption returned to the shell. A retry reused downloaded archives and configured aria2. No exit codes or cleanup inspection captured. |
| VAL-016 | Ctrl+C during Guest Additions configuration and subsequent retry | Same guest | Passed | Setup and trigger processing continued after visible Ctrl+C input. Bootstrap stopped before release retrieval. The retry passed package and executable checks without reinstalling and reached the known 404. This verifies recovery to the download stage only. |
| VAL-017 | Maintainer desktop integration checks | Same guest | Passed | Clipboard and file transfers work. |
| VAL-018 | Repeat automatic display resizing | Same guest | Failed | Previously worked after reboot and enabling auto-resize. Later reported unavailable. Cause and reproducibility unknown. Track separately from package installation and AC-012. |
| VAL-019 | Send INT to a waiting Dash parent from a short-lived foreground child | Development shell | Passed | The child finished before the handler ran. This isolated example does not establish signal delivery to the guest package manager. |
| VAL-020 | Maintainer ran `dpkg --audit` after interruption, 2026-12-13 | Lubuntu VM | Passed | No package inconsistencies reported. The interrupted command’s exit code and cleanup were not captured. |
| VAL-021 | Maintainer ran `pgrep -ai vbox` | Same guest | Passed | VBoxService and VBoxClient processes for clipboard, seamless, drag and drop, and VMSVGA were visible. Process presence does not establish reliable resizing (VAL-018). |
| VAL-022 | Closeout rerun at f95fa31 on 2026-12-13 | Isolated development | Passed | All 61 offline cases passed. sh and dash syntax checks, ShellCheck and shfmt passed for all three scripts. No live provisioning performed by the agent. |

## 15. Handoff and Remaining Work

### Current Implementation State

The maintainer accepted the implementation, tests and documentation on
2026-12-13. The accepted code baseline is `f95fa31`.

### Completed Work

The standalone bootstrapper passed isolated validation and independent
review. The Lubuntu VM demonstrated package installation, Guest Additions,
clipboard and file exchange, and retries after interruption. The package
audit returned no findings. Display resizing worked once and later failed.

### Outstanding Work

Complete the [remaining M2 checks](../../tests/integration/bootstrap.md#remaining-m2-checks)
before milestone acceptance. Record new evidence with that follow-up.
This plan preserves the results available on the acceptance date.

### Materially Affected Files

- `bootstrap.sh`, `tests/unit/bootstrap.sh`, `tests/fixtures/bootstrap-command.sh`
- `tests/integration/bootstrap.md`, `README.md`, `docs/testing.md`, `docs/development-standards.md`
- `docs/adr/0016-virtualbox-guest-additions.md`, `docs/adr/index.md`, `docs/architecture.md`, `docs/roadmap.md`
- `docs/contracts/bootstrap.md`, `docs/plans/0002-bootstrapper.md`, `docs/plans/index.md`

### Current Blockers

The M4 entry point and a published D2-compatible archive are required for
AC-010. Review the upstream executable and obtain authorization before
further privileged VM testing.

### Last Validation Outcome

See VAL-020–022 for the package audit, guest processes and offline rerun.

### Recommended Next Action

Collect the remaining VM evidence independently of release publication.
Coordinate M4 and initial packaging for the live handoff.

## 16. Definition of Done

- [x] Implement the approved scope and maintain the contract and documentation.
- [x] Apply the architectural decisions and development standards.
- [x] Develop and pass automated tests alongside the implementation.
- [x] Exercise safe retries and record the observed limits of VM testing.
- [x] Complete independent review and resolve blocking findings.
- [x] Record maintainer acceptance and transfer outstanding integration checks to M2.

Full live validation remains a milestone requirement under §17.2.

## 17. Approval and Acceptance Record

### 17.1 Implementation Approval

| Field | Value |
|---|---|
| Status | Approved |
| Approved By | Project maintainer, “Approve PLAN-0002 and proceed” |
| Approval Date | 2026-12-12 |
| Approved Scope Reference | PLAN-0002 at c26b5ac |
| Approval Conditions | OQ-001–003 accepted on 2026-12-12. Implementation and isolated testing only. Privileged use requires prior upstream review and separate authorization. |

Implementation must not begin until the required human approval has been obtained.

### 17.2 Approved Scope Changes

| Date | Change | Rationale | Approval |
|---|---|---|---|
| 2026-12-12 | Noninteractive bootstrap installs and automatic Ubuntu Guest Additions on detected VirtualBox guests in bootstrap.sh | Clipboard and file exchange before release availability | Maintainer requested noninteractive installs and explicitly approved automatic detection and scope update. Live execution remains separate. |
| 2026-12-13 | Separate implementation acceptance from the remaining live checks in §12. | Preserve M2 and release requirements while closing the implemented work. | Maintainer explicitly accepted the bootstrap implementation and transferred remaining validation to the M2 follow-up before milestone acceptance. |

### 17.3 Final Acceptance

| Field | Value |
|---|---|
| Status | Accepted |
| Accepted By | Project maintainer |
| Acceptance Date | 2026-12-13 |
| Outstanding Conditions | None for PLAN-0002. M2 remains open under §17.2. |

The maintainer retains final M2 and release acceptance authority.
