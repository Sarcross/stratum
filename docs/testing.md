# Stratum Testing

## 1. Purpose

This document establishes the testing strategy, validation
requirements, and acceptance expectations for Stratum.

Testing is an integral part of implementation.

The framework performs system provisioning operations that may
require administrative privileges. Validation must therefore
account for both functional correctness and safe execution.

## 2. Testing Philosophy

Stratum develops implementation and tests together.

Testing should:

- Verify documented behaviour.
- Identify regressions.
- Validate architectural constraints.
- Exercise representative failure conditions.
- Support safe re-execution.
- Verify security-sensitive boundaries.
- Provide observable implementation evidence.
- Minimize unnecessary modification of development systems.

Tests should verify meaningful behaviour rather than exist
solely to increase coverage statistics.

## 3. Testing Environments

### 3.1 Development Environment

The primary development environment is Windows Subsystem for Linux.

The development environment is suitable for:

- Shell syntax validation.
- Static analysis.
- Formatting validation.
- Unit tests.
- Mocked functional tests.
- Isolated filesystem tests.
- Non-destructive development tooling.

The development environment must not be treated as a disposable
provisioning target.

### 3.2 Integration Testing Environment

The primary integration testing environment is a disposable
Lubuntu virtual machine.

The integration environment is suitable for:

- Actual bootstrap execution.
- Real package installation.
- APT-Fast installation and configuration.
- Sudo authorization lifecycle validation.
- Interactive terminal testing.
- Release artifact retrieval.
- End-to-end provisioning.
- Interrupted execution testing.
- Safe re-execution testing.

Integration testing involving actual system modification requires
explicit authorization.

### 3.3 Additional Platforms

Additional Debian-based distributions may be introduced as
integration testing targets.

Compatibility claims must be supported by actual validation.

Do not assume that successful Lubuntu testing establishes
compatibility with every Debian-based distribution.

## 4. Validation Levels

Stratum distinguishes between the following validation levels.

| Level | Purpose |
|---|---|
| Syntax validation | Detect invalid shell syntax |
| Static analysis | Detect common shell implementation defects |
| Formatting validation | Verify consistent source formatting |
| Unit testing | Validate isolated implementation behaviour |
| Mocked functional testing | Validate workflows using controlled external commands |
| Integration testing | Validate behaviour against real system components |
| End-to-end testing | Validate the complete execution lifecycle |
| Independent review | Evaluate correctness, architecture, and security |
| Human acceptance | Establish final task approval |

Passing one validation level does not imply that all other
validation levels have been satisfied.

## 5. Syntax Validation

### 5.1 POSIX Bootstrapper

The standalone bootstrapper must be validated using a
POSIX-compatible shell.

Example:

    sh -n bootstrap.sh

Syntax validation should detect invalid shell constructs
before execution.

Syntax validation alone does not establish complete POSIX
compatibility or functional correctness.

### 5.2 Bash Framework

Bash components must be validated using Bash.

Example:

    bash -n setup.sh

Additional executable scripts and sourced libraries should
receive syntax validation appropriate to their intended shell.

## 6. Static Analysis

ShellCheck is the intended static analysis tool.

The bootstrapper should be analyzed according to its POSIX
shell requirements.

Example:

    shellcheck --shell=sh bootstrap.sh

Bash components should be analyzed according to their
Bash execution context.

Example:

    shellcheck --shell=bash setup.sh

Static analysis should identify potential issues involving:

- Unquoted expansions.
- Unexpected word splitting.
- Invalid shell constructs.
- Incorrect command substitution.
- Unused or incorrectly scoped variables.
- Portability concerns.
- Common error-handling defects.

Static analysis findings should be resolved where practical.

Necessary suppressions must be narrowly scoped and justified.

Static analysis is not a substitute for functional testing.

## 7. Formatting Validation

shfmt is the intended shell formatting tool.

Formatting validation should enforce the repository's established
indentation and shell conventions.

The bootstrapper and Bash framework may require different
language-specific formatter settings.

Exact formatting commands and tool versions will be established
when the validation infrastructure is implemented.

Agents should not reformat unrelated files as part of an
otherwise focused implementation task.

## 8. Unit Testing

Unit tests should validate isolated behaviour with minimal
external dependencies.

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

Unit tests should avoid actual administrative operations.

Bats is the proposed shell testing framework.

The testing framework and its installation requirements will
be finalized during implementation.

The bootstrapper's production runtime must not depend on the
unit testing framework.

## 9. Mocked Functional Testing

### 9.1 Purpose

Mocked functional tests validate workflows that would otherwise
require external services, administrative privileges, or
system modification.

Controlled test doubles may simulate commands such as:

- sudo
- apt-get
- apt-fast
- curl
- whiptail
- tar

Tests should verify that the framework invokes external commands
with appropriate arguments and handles their outcomes correctly.

### 9.2 Mock Behaviour

Test doubles may simulate:

- Successful command execution.
- Command failure.
- Missing commands.
- Invalid command output.
- Authorization failure.
- Network failure.
- Package installation failure.
- User cancellation.
- Interrupted execution.

Test doubles should provide deterministic behaviour suitable
for repeatable validation.

### 9.3 Test Isolation

Mocked tests must not unintentionally fall through to real
privileged or destructive commands.

Tests should use controlled execution environments and isolated
temporary resources.

Test-specific command resolution must not weaken production
execution security.

Avoid relying on undocumented production bypass mechanisms
to make tests pass.

### 9.4 Limitations

Mocked tests establish behaviour under simulated conditions.

They do not establish that real system utilities behave exactly
as the mocks represent.

Actual integration testing remains necessary for behaviour
dependent on real package management, sudo, networking, or
filesystem semantics.

## 10. Integration Testing

Integration testing validates Stratum against real system
components.

The disposable Lubuntu virtual machine is the primary
integration testing target.

Integration tests should account for:

- Initial platform state.
- Installed dependencies.
- User authorization.
- Network availability.
- Package repository availability.
- Release artifact availability.
- Terminal capabilities.
- Expected system modifications.

The target environment must be identified before executing
integration tests.

Do not execute actual provisioning against the WSL development
environment without explicit authorization.

## 11. Virtual Machine Baselines

Virtual machine snapshots provide repeatable integration
testing conditions.

Recommended baseline states include:

| Snapshot | Purpose |
|---|---|
| Clean Installation | Fresh operating system installation |
| Base System | Approved updates and virtualization support |
| Bootstrapped Environment | Bootstrap dependencies established |
| Provisioned Environment | Selected framework functionality executed |
| Validated Environment | Applicable integration validation completed |

Snapshot names and exact baseline contents may be refined
during testing.

The baseline used for a test should be recorded where it
materially affects the result.

Tests of missing bootstrap dependencies should use an
appropriate baseline rather than assume a standard desktop
installation lacks those dependencies.

The primary Lubuntu baseline does not by itself establish
minimal-system compatibility.

## 12. Bootstrapper Validation

Bootstrapper testing should validate the complete bootstrap
execution lifecycle.

### 12.1 Platform Validation

Test representative conditions including:

- Supported Debian-based platform.
- Unsupported platform.
- Missing platform identification information.
- Missing native package management utilities.
- Missing required authorization capability.

### 12.2 Dependency Management

Test representative conditions including:

- All bootstrap dependencies already installed.
- One or more dependencies missing.
- Package index refresh failure.
- Dependency installation failure.
- APT-Fast already installed.
- APT-Fast installation failure.
- Existing APT-Fast configuration.
- Whiptail already installed.
- Whiptail installation failure.

### 12.3 Authorization Lifecycle

Test representative conditions including:

- Successful initial authorization.
- Failed initial authorization.
- Successful authorization refresh.
- Authorization refresh failure.
- Authorization expiry.
- Keep-alive termination after successful execution.
- Keep-alive termination after failure.
- Keep-alive termination after interruption.

Mocked tests should validate process coordination.

Real integration testing should validate behaviour under
the target system's actual sudo timestamp policy.

### 12.4 Release Acquisition

Test representative conditions including:

- Successful release download.
- Unsuccessful HTTP response.
- Network interruption.
- Incomplete download.
- Invalid transport.
- Insecure redirect.
- Missing release artifact.
- Unreadable archive.

### 12.5 Archive Handling

Test representative conditions including:

- Valid release archive.
- Malformed archive.
- Absolute archive entry paths.
- Parent directory traversal.
- Unsafe symbolic links.
- Unsafe hard links.
- Unexpected special filesystem entries.
- Missing provisioning entry point.
- Invalid provisioning entry-point type.
- Extraction failure.

Use isolated test fixtures for malformed or unsafe archives.

Tests must not allow intentionally unsafe archive contents
to modify unrelated development resources.

### 12.6 Framework Execution

Test representative conditions including:

- Successful provisioning entry-point execution.
- Nonzero provisioning exit status.
- Provisioning initialization failure.
- User cancellation.
- Interrupted execution.

The bootstrapper must propagate the provisioning exit status
according to its component contract.

### 12.7 Cleanup

Verify that temporary resources are removed appropriately
following:

- Successful execution.
- Download failure.
- Archive validation failure.
- Extraction failure.
- Provisioning failure.
- User cancellation.
- Supported termination signals.

Verify that cleanup does not remove unrelated resources or
unintentionally replace meaningful execution outcomes.

## 13. Provisioning Module Validation

Each provisioning module should have validation appropriate
to its responsibilities.

Module testing should consider:

- Required dependencies.
- Supported platforms.
- Successful installation.
- Existing installation.
- Partial installation.
- Invalid configuration.
- External command failure.
- Existing user configuration.
- Repeated execution.
- Post-installation verification.

Module-specific acceptance criteria should be established in
the applicable component contract and implementation plan.

Provisioning modules should not require a live Whiptail
interface for ordinary functional testing.

## 14. Safe Re-Execution Testing

Safe re-execution is an accepted architectural requirement.

Testing should include repeated execution against previously
modified environments.

Verify where applicable that:

- Existing packages remain usable.
- Existing directories are reused safely.
- Managed configuration is not duplicated.
- User configuration is preserved.
- Partial failures can be retried.
- Existing installations are not unintentionally corrupted.
- Unselected components are not automatically removed.
- Temporary resources are managed correctly.

Strictly identical resulting system state is not required.

External package versions and release contents may change
between executions.

Record material differences where they affect validation.

## 15. Failure Testing

Testing must account for representative failure conditions.

Do not restrict validation to successful execution paths.

Failure testing should establish that:

- Critical failures are detected.
- Dependent operations do not continue incorrectly.
- Errors are communicated accurately.
- Exit statuses are meaningful.
- Temporary resources are cleaned up.
- Background processes are terminated.
- Existing user data remains protected.

Failure injection should use controlled mocks or isolated
integration environments where practical.

## 16. Interactive Interface Testing

Whiptail interface testing should account for:

- Successful confirmation.
- User cancellation.
- Escape or unsuccessful dialog outcomes.
- Empty component selection.
- Default selections.
- Invalid input.
- Terminal availability.
- Relevant terminal dimensions.
- Accurate progress reporting.

User cancellation must not be interpreted as authorization
to continue provisioning.

Automated tests may simulate dialog outcomes through controlled
test doubles.

Manual integration testing should validate the actual terminal
experience.

## 17. Security Validation

Security-sensitive implementation requires targeted validation.

Relevant requirements are documented in [Security](security.md).

Tests should verify applicable privilege boundaries, input
validation, archive safety, credential protection, and
filesystem cleanup behaviour.

Do not use real credentials in test fixtures.

Do not execute security-sensitive failure tests against
important development or production systems.

## 18. Test Organization

The intended test organization is:

    tests/
    ├── unit/
    ├── integration/
    ├── fixtures/
    └── mocks/

Directories should be introduced as their associated
functionality is implemented.

Tests should be organized according to component responsibility
and validation purpose.

Test names should describe the behaviour being verified.

Fixtures should contain only the data required for the
associated tests.

Do not commit generated test output or sensitive system data.

## 19. Validation Entry Point

Stratum intends to provide a centralized validation entry point.

Proposed path:

    tools/validate.sh

The validation entry point should coordinate applicable
non-destructive checks, including:

- Shell syntax validation.
- Static analysis.
- Formatting validation.
- Unit tests.
- Mocked functional tests.

Actual privileged integration testing must not be triggered
implicitly by the default local validation command.

Integration testing should require an explicitly selected
execution path and appropriate environment authorization.

The validation entry point is a planned capability and must
not be represented as available before implementation.

## 20. Automated Validation

GitHub Actions will provide automated repository validation
as the project matures.

Automated validation should execute relevant non-destructive
checks for repository changes.

Potential checks include:

- Shell syntax validation.
- ShellCheck.
- Formatting validation.
- Unit tests.
- Mocked functional tests.
- Release packaging validation.

Automated validation should not publish releases or modify
external systems without an explicitly authorized workflow.

The exact workflow triggers, tool versions, and runner
requirements will be established during implementation.

## 21. Validation Evidence

Validation results must reflect actual execution.

Implementation reports should identify:

- Validation command or procedure.
- Target environment.
- Relevant tool versions where material.
- Observed outcome.
- Failed checks.
- Skipped checks.
- Environmental limitations.
- Remaining validation requirements.

Use clear result classifications.

| Result | Meaning |
|---|---|
| Passed | Executed successfully |
| Failed | Executed and produced an unsuccessful result |
| Not Run | Required or relevant validation was not executed |
| Blocked | Validation could not execute because of an identified blocker |
| Not Applicable | Validation is not relevant to the assigned task |

Do not represent inspection, reasoning, or expected behaviour
as successful test execution.

A test that has not been executed must not be marked as passed.

## 22. Independent Review

Independent agent review follows implementation and applicable
automated validation.

The reviewer should inspect:

- Approved requirements.
- Actual implementation changes.
- Relevant architectural decisions.
- Component contracts.
- Test quality.
- Observed validation results.
- Security-sensitive behaviour.
- Known limitations.

Independent review should identify meaningful defects rather
than simply repeat the implementation summary.

Review requirements and severity classifications are documented
in [Contributing](../CONTRIBUTING.md).

## 23. Acceptance

Task acceptance requires satisfaction of the applicable
definition-of-done requirements.

Implementation completion, automated validation, independent
review, integration testing, and human acceptance must remain
distinct execution states.

Agents may report completed implementation and observed
validation outcomes.

Final acceptance remains the responsibility of the human
maintainer.

## 24. Testing Strategy Evolution

The testing strategy will evolve as implementation experience
identifies additional requirements.

New testing tools and infrastructure should be introduced
when justified by practical validation needs.

Changes must preserve the separation between safe development
validation and actual system provisioning.
