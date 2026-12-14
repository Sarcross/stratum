# CONTRACT-BOOTSTRAP: Standalone bootstrapper

## 1. Metadata

| Field | Value |
|---|---|
| Contract Identifier | CONTRACT-BOOTSTRAP |
| Component | Standalone bootstrapper (`bootstrap.sh`) |
| Status | Accepted |
| Implementation Status | Implemented, M2 validation pending |
| Issue | [#3](https://github.com/Sarcross/stratum/issues/3) |
| Milestone and release | M2, v0.1.0 |
| Created | 2026-12-12 |
| Last Updated | 2026-12-13 |

## 2. Purpose

A user with only the bootstrap script and a minimal Debian-based system
can prepare the host and launch the latest published Stratum framework.
The bootstrapper owns preparation and cleanup even while the framework runs.

## 3. Architectural Context

The bootstrapper runs before framework libraries are available. The release
provides `setup.sh`, which owns the v0.1.0 Whiptail welcome dialog and returns
control to the bootstrapper. Release packaging and publication belong to M7.

### Applicable Architecture Decision Records

The [accepted ADRs](../adr/index.md) govern these boundaries.

- ADR-001 through ADR-003 govern separation, standalone execution and shell compatibility.
- ADR-004, ADR-009 through ADR-012 govern release identity, trust, retrieval and format.
- ADR-005 and ADR-006 govern platform scope and safe re-execution.
- ADR-008 and ADR-015 govern privileges and authorization lifetime.
- ADR-013 and ADR-014 govern APT-Fast and Whiptail.
- [ADR-016](../adr/0016-virtualbox-guest-additions.md) covers Ubuntu VirtualBox guests.

### Related Contracts

No related component contract is established. Future release and orchestrator
contracts must agree with the handoff in §8.5.

### Related Documentation

- [Architecture](../architecture.md), §§6–7 and 13–16
- [Roadmap](../roadmap.md), M2 and v0.1.0
- [Security](../security.md), [development standards](../development-standards.md) and [testing](../testing.md)
- [Contract conventions](index.md)

## 4. Responsibilities

The bootstrapper validates the host, maintains temporary authorization,
establishes dependencies, retrieves and checks the release, supervises
the handoff and returns the result. It MUST NOT perform general upgrades,
select components, install development toolchains, configure user environments
or orchestrate provisioning modules.

## 5. Execution Context

| Concern | Requirement |
|---|---|
| Environment | Interactive Debian-based Linux with APT. Lubuntu is the initial validation target. |
| Interpreter | POSIX-compatible shell with `#!/bin/sh` |
| User | Standard user with sudo access |
| Invocation | Execute a local script from any working directory |
| Lifecycle | Bootstrapper remains the parent responsible for its workspace and authorization helper |

## 6. Preconditions

The following are the minimum conditions (D1). A missing interpreter
prevents startup. Once running, the script MUST report unmet conditions
before making package or configuration changes.

| ID | Precondition | Validation |
|---|---|---|
| PRE-001 | Debian or Debian-derived host with usable native package tools | Check distribution identity and release, `apt-get` and required capabilities. Reject unknown or incompatible environments. |
| PRE-002 | Non-root caller with an interactive terminal and `sudo` | Check identity, terminal and command availability before requesting authorization. |
| PRE-003 | Basic system utilities and private temporary storage | Check tools needed before installation and verify workspace creation and access. |

Debian ancestry alone does not establish compatibility. Availability of
repositories and GitHub is checked when needed. A failed acquisition
MUST stop the dependent stage.

## 7. Dependencies

### 7.1 Internal Dependencies

No checkout, shared library or installed Stratum component is required.
The only runtime handoff is to the downloaded framework described in §8.5.

### 7.2 External Dependencies

| Dependency | Purpose | Availability requirement |
|---|---|---|
| POSIX shell, basic utilities, sudo, apt-get | Startup and native package management | Present at startup (§6) |
| Distribution-compatible authenticated package sources | Establish missing dependencies | Available when installation is required |
| Bash, Whiptail | Framework execution and user interface | Established before launch |
| curl, CA certificates | Verified HTTPS | Established before release retrieval |
| tar, gzip | Archive inspection and extraction | Established before archive handling |
| APT-Fast, aria2 | Accelerated acquisition using apt-get | Installed and configured before release retrieval |
| Ubuntu Guest Additions | Guest desktop integration | Detected Ubuntu VirtualBox guests only, before retrieval |
| GitHub Releases | Latest published artifact | Accessible anonymously during retrieval |

Git, GitHub CLI, Python, Node.js and test frameworks MUST NOT be startup
requirements. The implementation plan must record and obtain approval for
each external dependency source and verification method, including APT-Fast.

## 8. Public Interfaces

### 8.1 Executable Entry Points

Run `./bootstrap.sh` or `sh /path/to/bootstrap.sh`. The interface
takes no arguments (D1). Unexpected arguments MUST be rejected before
system changes. Diagnostics go to standard error and identify the affected
stage and cause without disclosing secrets. No machine-readable output is
promised. The framework retains access to the interactive terminal.

### 8.2 Function Interfaces

None. Sourcing the script is unsupported.

### 8.3 Environment Variables

No Stratum-specific variables are required or exported as a public interface.
Environment settings MUST NOT bypass validation or select another release.

### 8.4 Configuration Interface

No bootstrap configuration file or version selector is supported.
System-wide APT-Fast configuration persists under the rules in §16.

### 8.5 File and Directory Interfaces

| Resource | Direction | Ownership and lifetime |
|---|---|---|
| [Latest stratum.tar.gz](https://github.com/Sarcross/stratum/releases/latest/download/stratum.tar.gz) | Input | GitHub release asset, downloaded privately for this run |
| Private workspace | Temporary | Invoking user, unique to this run, retained until consumers finish |
| Extracted release root | Input to framework | Fresh directory inside the workspace, separate from the archive |
| Installed packages and approved configuration | Persistent | System-managed, excluded from temporary cleanup |

Release interface (D2) — the archive root contains a readable,
executable regular `setup.sh` and a readable regular `VERSION` containing
the framework version. Additional framework files and directories may
appear beneath that root. The bootstrapper MUST launch `./setup.sh` once,
without arguments, from the extracted root as the invoking user.
The framework owns version identification and should record the executed
version for diagnostics. It MUST finish using the workspace before returning.

## 9. Behavioural Requirements

The [contract conventions](index.md) define requirement language.
D1–D5 identify accepted decisions in §19.

| ID | Requirement | Source |
|---|---|---|
| BOOTSTRAP-001 | The script MUST run independently using POSIX shell syntax and validate §6 before authentication and package changes. | ADR-002, ADR-003, ADR-005, D1 |
| BOOTSTRAP-002 | It MUST authenticate with `sudo -v` and start periodic non-interactive refresh only after success. It MUST supervise refresh through provisioning and handle loss under §13. | ADR-015, D3 |
| BOOTSTRAP-003 | It MUST inspect installed state, refresh indexes when needed, use native APT for missing APT-Fast prerequisites and verify required capabilities before use. | ADR-002, ADR-013 |
| BOOTSTRAP-004 | It MUST establish APT-Fast with apt-get and concurrent aria2 downloads, and ensure Whiptail is available. Subsequent supported package installs SHOULD use APT-Fast. | ADR-013, ADR-014 |
| BOOTSTRAP-005 | It MUST retrieve only the latest published asset in §8.5 and reject HTTP errors, TLS failures, insecure redirects and incomplete transfers. | ADR-004, ADR-009–012 |
| BOOTSTRAP-006 | It MUST validate the entire archive for readability, layout and safe entries before extraction, enforce confinement during extraction and verify the extracted handoff before launch. | ADR-009, ADR-012, D2 |
| BOOTSTRAP-007 | It MUST wait for the framework and preserve its exit status under §14. Fatal bootstrap failures MUST prevent subsequent launch. | ADR-002, D5 |
| BOOTSTRAP-008 | It MUST stop and reap its refresh helper and remove verified run-owned temporary resources on success, failure, cancellation and supported interruption. | ADR-015, Issue #3, D5 |
| BOOTSTRAP-009 | It MUST preserve existing data and handle repeated and partial execution under §16. | ADR-006, D4 |
| BOOTSTRAP-010 | After checking the transaction, bootstrap MUST install missing packages without requesting package confirmation. Initial sudo authentication and framework interaction remain separate. | Maintainer scope update |
| BOOTSTRAP-011 | On detected Ubuntu VirtualBox guests, bootstrap MUST establish authenticated Guest Additions before release retrieval. Preserve manual installations and skip guest changes when identification or existing state is uncertain. | ADR-016 |

## 10. Execution Lifecycle

1. Validate invocation, host, user, terminal and startup tools.
2. Establish temporary authorization and start supervised refresh.
3. Establish missing dependencies, configure APT-Fast and verify Whiptail and applicable Guest Additions.
4. Retrieve the latest release into private storage.
5. Inspect the archive, extract safely and validate the extracted interface.
6. Launch the framework, wait for termination and capture its status.
7. Stop refresh, release temporary resources and return the result.

Every early exit MUST perform applicable cleanup for resources already
acquired. Cleanup MUST wait until no managed child is using the workspace.

## 11. Privilege Requirements

| Operation | Privilege | Rationale |
|---|---|---|
| Authorization validation and refresh | Explicit sudo authentication operations | Respect host timestamp policy |
| Index updates, package installation and necessary system configuration | Targeted sudo per administrative operation | Modify protected system state |
| Platform checks, release download, inspection, extraction, launch and workspace cleanup | Invoking user | No administrative access required |

## 12. Security Invariants

| ID | Invariant | Verification |
|---|---|---|
| SEC-001 | The bootstrapper MUST NOT retain credentials, prompt from the refresh helper, modify sudoers or elevate the entire script or framework. | Inspect privilege calls and trace identity and prompts. |
| SEC-002 | It MUST preserve APT authentication, native executables and repository verification. It MUST NOT add incompatible sources, trust unverified keys or alias native commands. | Inject verification failures and compare package configuration. |
| SEC-003 | It MUST verify HTTPS certificates and require HTTPS at every redirect. | Exercise failed certificates and redirects with test doubles. |
| SEC-004 | It MUST reject unsafe or ambiguous archive contents under D2 and MUST NOT apply archive ownership or privileged modes. | Exercise hostile fixtures and check paths outside the workspace remain unchanged. |
| SEC-005 | It MUST treat external values as data, protect private storage and verify ownership and target identity before removal. | Inspect argument handling and simulate substituted paths. |

D2 permits only regular files and directories with unambiguous
relative paths. Reject absolute names, parent traversal, duplicate normalized
destinations, file/directory collisions, symbolic and hard links, special
files and entries whose effective paths or types cannot be validated.
A failed check MUST prevent extraction or, if detected afterward, execution.

HTTPS and structural checks rely on GitHub and repository security. They
do not independently authenticate the publisher or establish code safety.

## 13. Failure Behaviour

| Condition | Required response | Result |
|---|---|---|
| Invalid invocation, failed preflight or denied authentication | Report the failed condition and stop. | No package changes or launch |
| Refresh cannot start or authorization is lost before launch (D3) | Report loss, stop progression and clean up once active operations settle safely. | No launch |
| Refresh fails while the framework runs (D3) | Warn immediately, stop failed refresh and wait for the framework. Each privileged operation remains subject to foreground sudo authorization. | Preserve framework status |
| Dependency, trust or configuration failure | Report the failed dependency or conflict. Skip dependent operations. | No launch |
| Download, archive, extraction or entry-point failure | Report the failed stage and discard run-owned temporary data safely. | No launch |
| Framework returns a failure or cancellation | Capture the result and perform cleanup. | Preserve framework status |
| HUP, INT or TERM (D5) | Stop progression, request termination of an active framework, wait for managed children and clean up. | Apply §14 |
| Cleanup cannot complete | Attempt remaining safe cleanup and report the affected resource and recovery need. Never remove an uncertain target. | Apply §14 |

## 14. Exit and Return Status

| Outcome | Process status (D5) |
|---|---|
| Bootstrap failure or cancellation before successful launch | 1 |
| Signal before launch | 129 for HUP, 130 for INT, 143 for TERM |
| Framework launched | Exact observed child status, including zero, cancellation or signal-related failure |

After launch the child's result takes precedence, including when the parent
receives a signal. A cleanup error MUST be diagnosed separately and MUST NOT
replace the primary result. A zero child status therefore cannot by itself
confirm successful cleanup.

## 15. Postconditions

### 15.1 Successful Execution

| ID | Postcondition | Verification |
|---|---|---|
| POST-001 | Required tools remain usable and the validated framework completed successfully. | Check package state, observed launch and return value. |
| POST-002 | The helper has exited and run-owned temporary data has been removed. | Check process and filesystem state independently of status. |

### 15.2 Unsuccessful Execution

No failed prerequisite permits dependent execution. User data, unrelated
resources and persistent diagnostic logs remain protected. Cleanup failures
are visible. Completed package changes may persist. Automatic rollback is
outside this contract. Forced termination such as SIGKILL or power loss
can prevent cleanup.

### 15.3 Verification for implementation and milestone acceptance

The maintainer accepted PLAN-0002 on 2026-12-13 and assigned the remaining
live checks to the [M2 follow-up](../../tests/integration/bootstrap.md#remaining-m2-checks).
All of the following evidence is required before final milestone acceptance.

- Run POSIX syntax, ShellCheck and formatting checks. Execute the script
  outside the checkout under a POSIX shell.
- Use isolated doubles and fixtures to cover §§6–14, including stage ordering,
  failed authorization refresh before and after launch, interrupted downloads,
  unsafe archives, invalid entry points, cancellation, signals, exact status
  propagation and cleanup failure. Assert skipped operations and preserved data.
- Exercise every §16 scenario. Use an authorized disposable Lubuntu VM for
  actual package changes, sudo interaction and recovery. Never provision WSL.
- Demonstrate the published artifact and M4 welcome dialog end to end.
  Fixtures support earlier testing. Record limitations, update documentation,
  complete independent review, resolve blocking findings and obtain maintainer acceptance.

## 16. Safe Re-Execution

| Scenario | Required behaviour |
|---|---|
| Compatible installation | Reuse it and avoid duplicate package sources or configuration entries. |
| Existing APT-Fast configuration (D4) | Preserve compatible settings. Stop with a diagnostic if compatibility is uncertain or changes would overwrite user choices. |
| Partial installation | Recheck actual state and establish missing requirements where safe. Report conditions requiring manual repair. |
| Interrupted execution | Use a fresh workspace. Never assume ownership of stale files or processes. |
| Repeated success | Retrieve the current latest release without damaging prior installations or user data. |

## 17. Implementation References

| Plan | Scope | Status |
|---|---|---|
| [PLAN-0002](../plans/0002-bootstrapper.md) | M2 bootstrapper | Accepted |

PLAN-0002 records the approved dependency sources, verification methods,
implementation decisions and validation evidence.

## 18. Change History

| Date | Change | Rationale | Approval |
|---|---|---|---|
| 2026-12-12 | Initial contract | Define M2 behaviour for Issue #3 | Accepted by the maintainer |
| 2026-12-12 | Noninteractive package installation and VirtualBox guest support | Enable VM iteration before release retrieval | Maintainer scope approval |
| 2026-12-13 | Assign outstanding live verification to M2 | Separate implementation and milestone acceptance without changing runtime requirements | Maintainer approval, PLAN-0002 §17.2 |

## 19. Acceptance Record

### Accepted decisions

| Decision | Accepted choice | Consequence |
|---|---|---|
| D1 — Startup (§§6, 8.1) | Require a non-root interactive caller, native tools and no arguments. Reject unidentified platforms. | Hosts missing sudo or native package tools need manual preparation. |
| D2 — Release interface (§§8.5, 12) | Require root-level executable `setup.sh` and `VERSION`, regular files and directories only. | M4 and release packaging must use this layout. Wrapper directories and links are unsupported. |
| D3 — Authorization loss (§13) | Abort before launch. During provisioning, warn and let the child finish under normal sudo policy. | A later privileged step may prompt or fail. |
| D4 — Configuration conflicts (§16) | Stop when existing APT-Fast settings cannot safely be reused. | The user resolves conflicting settings before retrying. |
| D5 — Interrupts and cleanup (§§13–14) | Handle HUP, INT and TERM. Preserve the launched child's status even after cleanup errors. | Callers must inspect diagnostics for cleanup failures. |

| Field | Value |
|---|---|
| Status | Accepted |
| Accepted By | Project maintainer |
| Acceptance Date | 2026-12-12 |
| Acceptance Conditions | Accepted as written, including D1–D5. No outstanding conditions. |
