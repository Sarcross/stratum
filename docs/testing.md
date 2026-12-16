# Stratum Testing

## 1. Purpose

This document establishes the testing strategy, validation requirements, and acceptance expectations for Stratum. The framework performs system provisioning operations that may require administrative privileges. Validation must therefore account for both functional correctness and safe execution.

## 2. Testing Philosophy

Stratum develops implementation and tests together. Tests should verify meaningful behaviour rather than exist solely to increase coverage statistics.

Testing should:

- Verify documented behaviour
- Identify regressions
- Validate architectural constraints
- Exercise representative failure conditions
- Support safe re-execution
- Verify security-sensitive boundaries
- Provide observable implementation evidence
- Minimize unnecessary modification of development systems

## 5. Validation Levels

Stratum distinguishes between the following validation levels. Passing one validation level does not imply that all other validation levels have been satisfied.

| Level | Purpose |
|---|---|
| Syntax validation | Detect invalid shell syntax |
| Static analysis | Detect common shell implementation defects |
| Formatting validation | Verify consistent source formatting |
| Unit testing | Validate isolated implementation behaviour |
| Integration testing | Validate behaviour against real system components |
| End-to-end testing | Validate the complete execution lifecycle |
| Independent review | Evaluate correctness, architecture, and security |
| Human acceptance | Establish final task approval |

## 6. Syntax Validation

### 6.1 POSIX Bootstrapper

The standalone bootstrapper must be validated using a POSIX-compatible shell. Syntax validation should detect invalid shell constructs before execution. Syntax validation alone does not establish complete POSIX compatibility or functional correctness.

Example:

    sh -n bootstrap.sh


### 6.2 Bash Framework

Bash components must be validated using Bash.

Example:

    bash -n setup.sh

## 7. Unit Testing

Unit tests should validate isolated behaviour with minimal external dependencies. Unit tests should avoid actual administrative operations. Bats is the proposed shell testing framework. The bootstrapper's production runtime must not depend on the unit testing framework.

Suitable unit testing targets include:

- Input validation.
- Platform identification logic.
- Configuration parsing.
- Path resolution.
- Exit-status handling.
- Command argument construction.
- Dependency selection.
- Error handling.
- Temporary resource management.
- Module selection logic.

## 8. Integration Testing

Identify the target before running integration tests. Never provision the WSL development environment. Follow the [security requirements](security.md) for tests that perform actual provisioning in a disposable VM.

Integration tests should account for:

- Initial platform state
- Installed dependencies
- User authorization
- Network availability
- Package repository availability
- Release artifact availability
- Terminal capabilities
- Expected system modifications

## 9. Bootstrapper Validation

Bootstrapper testing should validate the complete bootstrap
execution lifecycle.

- Platform Validation
- Dependency Management
- Authorization Lifecycle
- Release Acquisition
- Archive Handling
- Framework Execution
- Cleanup

### Offline bootstrap checks

From the repository root as an ordinary user, run the following checks.

```sh
for file in bootstrap.sh tests/unit/bootstrap.sh tests/fixtures/bootstrap-command.sh
do
    sh -n "$file" && dash -n "$file" || exit 1
    shellcheck -s sh "$file" || exit 1
    shfmt -ln posix -i 4 -d "$file" || exit 1
done
sh tests/unit/bootstrap.sh
```

The shell harness copies the standalone script into a private temporary
directory and substitutes target paths, a fixture digest, a short refresh
interval and simulated host checks in the copy. It runs outside the checkout
with an allowlist of local commands. The dispatcher simulates sudo, APT,
network responses and ownership. The tests build local archives with GNU
tar and gzip. They exercise a simulated child and the real M4 entry point
with a Whiptail double under a pseudo-terminal. The M4 cases compare observed
child and parent statuses, verify helper and workspace cleanup and use the
[setup test prerequisites](#minimal-provisioning-orchestrator).
They need a non-root user, GNU coreutils, standard text tools,
findutils, Dash, Bash, tar and gzip. No live dependency or release is fetched.

Real terminal, authentication, package and HTTPS behaviour require the
[disposable Lubuntu procedure](../tests/integration/bootstrap.md).
[PLAN-0002 §14](plans/0002-bootstrapper.md#14-validation-evidence) records
the implementation results. Use the [M2 follow-up](../tests/integration/bootstrap.md#remaining-m2-checks)
for outstanding checks and subsequent live evidence.

## 10. Provisioning Module Validation

Each provisioning module should have validation appropriate
to its responsibilities.

Module testing should consider:

- Required dependencies
- Supported platforms
- Successful installation
- Existing installation
- Partial installation
- Invalid configuration
- External command failure
- Existing user configuration
- Repeated execution
- Post-installation verification

Module-specific acceptance criteria should be established in
the applicable component contract and implementation plan.

## 11. Safe Re-Execution Testing

Safe re-execution is an accepted architectural requirement. Testing should include repeated execution against previously modified environments. Strictly identical resulting system state is not required. External package versions and release contents may change between executions.

Verify where applicable that:

- Existing packages remain usable
- Existing directories are reused safely
- Managed configuration is not duplicated
- User configuration is preserved
- Partial failures can be retried
- Existing installations are not unintentionally corrupted
- Unselected components are not automatically removed
- Temporary resources are managed correctly


## 12. Failure Testing

Testing must account for representative failure conditions. Do not restrict validation to successful execution paths.

## 13. Interactive Interface Testing

Whiptail interface testing should account for:

- Successful confirmation
- User cancellation
- Escape or unsuccessful dialog outcomes
- Empty component selection
- Default selections
- Invalid input
- Terminal availability
- Relevant terminal dimensions
- Accurate progress reporting

User cancellation must not be interpreted as authorization to continue provisioning. Automated tests may simulate dialog outcomes through controlled test doubles. Manual integration testing should validate the actual terminal experience.

### Shared UI library

From the repository root as an ordinary user, run the isolated checks.

```bash
for file in lib/ui.sh tests/unit/ui.sh tests/fixtures/ui-whiptail.sh
do
    bash -n "$file" || exit 1
    shellcheck -s bash "$file" || exit 1
    shfmt -ln bash -i 4 -d "$file" || exit 1
done
bash tests/unit/ui.sh
```

The harness uses Bash, GNU coreutils, diffutils, Linux /proc and util-linux `script`.
A private pseudo-terminal exercises the actual stream checks. The child
uses a restricted PATH containing only a Whiptail double or no commands.
The fixture records arguments and simulates outcomes without launching
a real dialog. Follow the [Lubuntu procedure](../tests/integration/ui.md)
to check real option parsing, rendering, keyboard input and recovery.

### Minimal provisioning orchestrator

From the repository root as an ordinary user, run the isolated checks.

```bash
for file in setup.sh tests/unit/setup.sh tests/fixtures/ui-whiptail.sh
do
    bash -n "$file" || exit 1
    shellcheck -x -s bash "$file" || exit 1
    shfmt -ln bash -i 4 -d "$file" || exit 1
done
test -x setup.sh || exit 1
bash tests/unit/setup.sh
```

The setup harness copies the entry point, version and library to a private
release directory. It uses Bash, GNU coreutils, sed, grep, diffutils,
util-linux `script` and Linux procfs. The restricted PATH exposes only
Bash, cmp, sleep, stty and the controlled Whiptail fixture. The tests
exercise invalid releases, repeated execution and signals before and
after fork. One case injects TERM before the supervisor records the worker
PID. It confirms the worker reached startup after TERM was latched, checks
that no dialog ran and verifies status 143 and worker cleanup.
A double changes echo and canonical input on the private
pseudo-terminal. The harness compares complete `stty -g` snapshots after
interruption and forced shutdown without host provisioning. A disposable copy simulates root identity.

Run the shared UI suite above and the [offline bootstrap checks](#offline-bootstrap-checks)
for regression coverage. The [Lubuntu procedure](../tests/integration/setup.md)
checks real keyboard input, rendering and terminal restoration separately.

## 14. Security Validation

Relevant requirements are documented in [Security](security.md).

## 15. Test Organization

The intended test organization is:

    tests/
    ├── unit/
    ├── integration/
    └── fixtures/

Directories should be introduced as their associated functionality is implemented. Tests should be organized according to component responsibility and validation purpose. Test names should describe the behaviour being verified. Fixtures should contain only the data required for the associated tests. Do not commit generated test output or sensitive system data.

## 16. Automated Validation

GitHub Actions will provide automated repository validation as the project matures. Automated validation should execute relevant non-destructive checks for repository changes. Automated validation should not publish releases or modify external systems without an explicitly authorized workflow.

Potential checks include:

- Shell syntax validation
- ShellCheck
- Formatting validation
- Unit tests
- Release packaging validation

## 17. Validation Evidence

Validation results must reflect actual execution.

Implementation reports should identify:

- Validation command or procedure
- Observed outcome
- Failed checks
- Skipped checks

Use clear result classifications.

| Result | Meaning |
|---|---|
| Passed | Executed successfully |
| Failed | Executed and produced an unsuccessful result |
| Not Run | Required or relevant validation was not executed |
| Blocked | Validation could not execute because of an identified blocker |
| Not Applicable | Validation is not relevant to the assigned task |
