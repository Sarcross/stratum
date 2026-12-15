# CONTRACT-UI: Shared user interface library

## 1. Metadata

| Field | Value |
|---|---|
| Contract Identifier | CONTRACT-UI |
| Component | Shared user interface library (`lib/ui.sh`) |
| Status | Accepted |
| Implementation Status | Implemented, Lubuntu functional checks passed |
| Issue | [#6](https://github.com/Sarcross/stratum/issues/6) |
| Milestone and release | M3, v0.1.0 |
| Created | 2026-12-14 |
| Last Updated | 2026-12-14 |

## 2. Purpose

Give M4 one way to display the welcome message and learn whether the
user acknowledged it. Only an informational dialog is in scope.

## 3. Architectural Context

[ADR-001](../adr/0001-modular-architecture.md) separates orchestration
and shared libraries. [ADR-014](../adr/0014-whiptail-terminal-interface.md)
places Whiptail operations inside this library.

Under [CONTRACT-BOOTSTRAP §8.5](bootstrap.md#85-file-and-directory-interfaces),
the standalone bootstrapper launches `./setup.sh` from the extracted
release root. The bootstrapper has no dependency on this library.

See [Architecture §§7–8](../architecture.md), the [M3 and M4 roadmap](../roadmap.md)
and [Development standards](../development-standards.md).

## 4. Responsibilities

- The library owns Whiptail invocation, dialog layout and reporting the result.
- M4 owns initialization, version identification, welcome text, when to
  display it, handling the result, signal policy and framework exit status.
- Selection, confirmation, provisioning and additional UI backends are
  outside this contract.

## 5. Execution Context

| Concern | Requirement |
|---|---|
| Environment | Debian-based Linux, interactive foreground session for display |
| Interpreter | Bash in the provisioning framework |
| Identity and privilege | Invoking user, no elevation |
| Invocation | Source the library, then call its function synchronously |
| Lifecycle owner | M4 (`setup.sh`) |

## 6. Preconditions

| ID | Precondition | Validation |
|---|---|---|
| PRE-001 | Bash can read the library from the trusted release root. | M4 checks sourcing succeeds before calling the function. |
| PRE-002 | Whiptail is executable at invocation time. | The library handles a missing or unusable command. |
| PRE-003 | Standard input and output connect to the interactive terminal. `TERM` identifies a usable terminal and the dialog fits. | The library checks both descriptors and rejects unset, empty or `dumb` terminal types before display. It handles terminal initialization and sizing failures reported by Whiptail. |

PRE-002 and PRE-003 apply only to a dialog call. M4 supplies a foreground
session with input and output on the same terminal. The library owns
sizing. No fixed screen dimensions are part of the caller interface.

## 7. Dependencies

### 7.1 Internal Dependencies

None. No shared initialization, logging or configuration is required.

### 7.2 External Dependencies

Bootstrap establishes Bash and Whiptail. The library uses the Whiptail
message box with a single OK button. It requires no new runtime dependency.

## 8. Public Interfaces

### 8.1 Executable Entry Points

None. Direct execution is unsupported.

### 8.2 Function Interfaces

`ui_message "$title" "$message"` takes exactly two nonempty Bash strings,
in that order. M4 supplies a single-line title and a plain-text message
which may contain line breaks. The caller supplies displayable text
without terminal control sequences. No options or layout arguments exist.

The only outputs are terminal presentation, diagnostics on standard error
and the return status in §14. There is no machine-readable output.
M4 MUST check the call in a context that handles nonzero returns explicitly,
including when Bash errexit is enabled. It MUST treat only zero as
acknowledgement. Acknowledgement grants no permission to provision.

### 8.3 Environment Variables

The call uses the caller's `PATH` for command lookup and `TERM` for terminal
capabilities. No Stratum variables are required or exported.

### 8.4 Configuration Interface

None.

### 8.5 File and Directory Interfaces

M4 MUST source the readable `lib/ui.sh` from the extracted release root.
If loading fails, M4 MUST report the failure and stop before calling the
function. The library requires no writable paths.

## 9. Behavioural Requirements

The [contract conventions](index.md) define requirement language.

| ID | Requirement | Source |
|---|---|---|
| UI-001 | Sourcing MUST return zero on success and only define library functions. It MUST NOT check dependencies, interact, emit output or alter shell options, traps, variables, working directory or file descriptors. | #6 |
| UI-002 | The function MUST reject incorrect argument counts and empty arguments before display. | §8.2 |
| UI-003 | The function MUST enforce the checks in §6 and MUST NOT open another terminal, prompt on a stream or retry automatically. | #6, ADR-014 |
| UI-004 | For a valid call with prerequisites met, the library MUST request exactly one informational dialog and wait for its outcome. It MUST preserve title and message as separate data arguments, including spaces, quotes, leading hyphens and message line breaks. | #6, ADR-014 |
| UI-005 | The function MUST return according to §14 without exiting the caller or installing signal handlers. It MUST preserve caller shell state as in UI-001, apart from the documented I/O and status. | #6, development standards |

## 10. Execution Lifecycle

M4 loads the library, prepares the welcome content and calls the function.
The library checks the inputs and display prerequisites, presents the
dialog if possible and returns the outcome. M4 decides how to finish.

## 11. Privilege Requirements

All operations MUST run as the invoking user. The library MUST NOT use sudo.

## 12. Security Invariants

Consistent with [Security](../security.md), the library MUST treat both
arguments as data. It MUST NOT evaluate them as shell code or allow them
to select Whiptail options. It MUST NOT install software, access the
network, modify system configuration or persist data. The caller retains
ownership of the terminal and release files.

## 13. Failure Behaviour

| Condition | Required response |
|---|---|
| Wrong arity, empty input, failed terminal precheck or unavailable Whiptail | Return failure without displaying a dialog. Identify the failing condition on standard error without echoing the supplied content. |
| Escape, cancellation or ambiguous failure | Return non-success without claiming a particular cause or displaying another dialog. |
| Launch, rendering or other execution error | Return non-success. Preserve available error diagnostics on standard error. |
| Whiptail interrupted while Bash continues | Return non-success. Leave caller signal handling intact. |

Whiptail's manual (`whiptail(1)`, Diagnostics) assigns status 255 to
both Escape and internal errors. M4 MUST NOT infer a deliberate
cancellation from an unsuccessful result. A signal terminating the
calling shell can prevent any function return.

## 14. Exit and Return Status

| Function return | Meaning |
|---|---|
| `0` | Whiptail reported acknowledgement (status zero). |
| `1` | No acknowledgement. Includes local validation failures, launch failures and every nonzero Whiptail result. |

M4 needs only the acknowledgement outcome. The library normalizes child
statuses. This leaves the bootstrapper's obligation to propagate the
exact **framework process** status under [CONTRACT-BOOTSTRAP §14](bootstrap.md#14-exit-and-return-status)
unchanged.

## 15. Postconditions

### 15.1 Successful Execution

One dialog was acknowledged. Control returns to M4 with no pending
library work or persistent state.

### 15.2 Unsuccessful Execution

No acknowledgement is recorded. The library leaves no background work
or files and takes no further action.

## 16. Safe Re-Execution

Repeated sourcing MUST remain silent and safe. Each call MUST use only
its current inputs and environment. A prior success, failure or interrupted
dialog MUST NOT suppress a later dialog or determine its result.

### Verification

Follow [Testing](../testing.md) for the implementation of issue #6.

- Run Bash syntax checks and ShellCheck. Inspect privilege boundaries,
  dependency use and independence of the standalone bootstrapper.
- Source twice without a terminal or Whiptail. Compare shell state and
  output before and after sourcing and calls, including failures.
- Use controlled doubles to check argument boundaries, special characters,
  invocation count, invalid calls, missing commands, redirected streams,
  invalid `TERM` and statuses including 0, 1, 255 and signal-related failure.
  Confirm the caller continues and a later valid call succeeds.
- In a disposable Lubuntu VM verify real rendering, keyboard input, OK,
  Escape, interruption, constrained terminal dimensions and terminal
  usability after return. Record limitations and obtain independent review.

## 17. Implementation References

[PLAN-0004](../plans/0004-shared-ui-library.md) covers implementation and validation for issue #6.

## 18. Change History

| Date | Change | Rationale | Approval |
|---|---|---|---|
| 2026-12-14 | Initial proposal | Define the M4 informational dialog for issue #6 | Accepted by the maintainer |

## 19. Acceptance Record

| Field | Value |
|---|---|
| Status | Accepted |
| Accepted By | Project maintainer |
| Acceptance Date | 2026-12-14 |
| Acceptance Conditions | None recorded |
