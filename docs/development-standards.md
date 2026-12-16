# Stratum Development Standards

## 1. Purpose

This document establishes the implementation conventions and code quality expectations for Stratum. The standards apply to human and agent-assisted contributions.

Architectural requirements are maintained separately in [Architecture](architecture.md) and the [Architecture Decision Records](adr/index.md).

## 2. General Principles

Stratum implementation should prioritize:

- Correctness
- Clarity
- Maintainability
- Safe re-execution
- Explicit behaviour
- Appropriate error handling
- Minimal privilege escalation
- Separation of concerns

## 3. Language Boundaries

### 3.1 Bootstrapper

The standalone bootstrapper must use POSIX-compatible shell syntax. The bootstrapper must not depend on Bash-specific language features.

Interpreter declaration:

    #!/bin/sh

### 3.2 Provisioning Framework

The provisioning framework may use Bash-specific functionality.

Interpreter declaration for executable Bash entry points:

    #!/usr/bin/env bash

Bash features should be used where they improve clarity, correctness, or maintainability. Do not require additional language runtimes for core framework execution without architectural justification and approval.

### 3.3 Shared Libraries

Shared libraries should use the language appropriate to their execution context. A library intended for use by the POSIX bootstrapper must remain POSIX-compatible. Libraries used exclusively by the Bash provisioning framework may use Bash-specific functionality. The standalone bootstrapper must not require repository-local libraries before the release artifact has been retrieved.

## 4. File Conventions

| Concern | Standard |
|---|---|
| Encoding | UTF-8 |
| Line endings | LF |
| Indentation | Four spaces |
| Shell script extension | `.sh` |
| File naming | Lowercase kebab-case |
| Directory naming | Lowercase kebab-case |
| Documentation format | Markdown |
| Final newline | Required |

Established repository conventions and conventional filenames may be exceptions to the general naming policy.

## 5. Naming Conventions

Stratum favours descriptive, long-form identifiers.

Names should communicate responsibility and intent without requiring unnecessary interpretation.

### 5.1 Functions

Function names use lowercase snake_case.

Prefer:

    initialize_environment
    validate_target_platform
    install_dependencies
    configure_package
    download_artifact
    cleanup_temporary_resources

Avoid unnecessarily abbreviated names:

    init_env
    val_platform
    install_deps
    cfg_pkg
    dl_artifact
    cleanup_tmp

Function names should generally describe an action.

### 5.2 Variables

Ordinary implementation variables use lowercase snake_case. Use descriptive names appropriate to the variable's scope. Avoid single-character variables except where their meaning is conventional and immediately apparent.

### 5.3 Constants

Constants use uppercase snake_case. Constants should be declared read-only where appropriate. Do not represent mutable execution state as a constant.

### 5.4 Framework Environment Variables

Environment variables exposed as part of the Stratum framework use the `STRATUM_` prefix.

Examples:

    STRATUM_VERSION
    STRATUM_ROOT_DIRECTORY
    STRATUM_LOG_DIRECTORY

Avoid exporting internal variables unless child processes require them.

Document environment variables that form part of a supported component interface.

### 5.5 Established Technical Terms

Common technical terms and established acronyms may be retained where their meaning is clear. Long-form naming should improve clarity rather than mechanically expand familiar technical terminology.

## 6. Function Design

Functions should have focused and clearly defined responsibilities.

Prefer functions that:

- Perform a coherent operation
- Have identifiable inputs and outputs
- Communicate failure through exit status
- Minimize hidden dependencies
- Can be tested independently where practical
- Avoid unnecessary side effects

Write for a maintainer who knows basic shell commands. Keep the main path
easy to follow, group editable defaults together and prefer explicit
branches over clever expansions. Before adding a defensive check, name
the failure it prevents and explain why existing tools do not cover it.
Line counts guide review. Preserve clarity and necessary protections.

Complex operations should be decomposed when doing so improves readability, testing, or error handling. Do not fragment straightforward operations into unnecessary layers of trivial functions.

### 6.1 Function Arguments

Use positional arguments for function inputs where appropriate. Assign meaningful names to arguments when this improves clarity. Validate required arguments before using them. Document function arguments as described in §15.

### 6.2 Function Outputs

Use exit statuses to communicate success or failure. Use standard output for values intended to be consumed by calling functions or processes. Use standard error for diagnostic output where appropriate. Do not mix diagnostic messages with machine-consumed output.

### 6.3 Variable Scope

Minimize global mutable state. Bash functions should use local variables where appropriate. The POSIX bootstrapper must not depend on non-standard local variable declarations. Where POSIX shell variable scope requires special handling, use explicit naming, function boundaries, or subshells as appropriate.

## 7. Shell Implementation Practices

### 7.1 Quoting

Quote variable expansions unless unquoted expansion is
intentional and justified.

Prefer:

    mkdir -p "$temporary_directory"

    curl --output "$release_archive_path" "$repository_url"

Avoid unintentional word splitting and pathname expansion.

Use quoted argument forwarding:

    "$@"

Do not construct executable shell commands through string concatenation when direct argument passing is sufficient.

### 7.2 Command Substitution

Prefer modern command substitution syntax:

    operating_system=$(uname -s)

Avoid legacy backtick syntax.

Validate command substitution outcomes where failure would affect subsequent execution.

### 7.3 Conditional Expressions

Use conditional syntax appropriate to the selected shell. POSIX-compatible code should use portable test expressions. Bash-specific conditional expressions may be used in the provisioning framework where appropriate. Do not introduce Bash-specific syntax into the standalone bootstrapper.

### 7.4 External Commands

Check command availability where the command is not an established execution prerequisite. Use explicit command arguments and documented options. Prefer stable scripting interfaces over interfaces intended primarily for interactive use. For native APT operations, prefer `apt-get` over `apt` in automated scripts.

### 7.5 Shell Options

Shell options must be selected deliberately. Do not assume that `set -e` provides comprehensive error handling. Explicitly validate the outcomes of critical operations. The bootstrapper must not depend on Bash-specific shell options, including `pipefail`. Bash scripts may use stricter shell options where their behaviour is understood and compatible with the implementation. Account for expected nonzero exit statuses from conditional commands and interactive cancellation.

### 7.6 Unsafe Evaluation

Avoid `eval` and unnecessary shell interpretation. Do not execute arbitrary configuration values as shell code. Do not source untrusted external configuration files. Use explicit parsing and validated configuration values.

## 8. Error Handling

### 8.1 Exit Status

An exit status of zero indicates success. A nonzero exit status indicates failure or another documented non-success outcome. Component-specific exit statuses should be documented when callers need to distinguish between outcomes. Preserve meaningful child process exit statuses where required by the component contract.

### 8.2 Critical Operations

Critical operations must have explicit failure handling.

Examples include:

- Privilege authorization
- Package installation
- Artifact download
- Archive validation
- Archive extraction
- Framework initialization
- Provisioning module execution

Do not continue after a failure when subsequent operations depend on the failed operation.

### 8.3 Error Messages

Error messages should identify:

- The operation that failed
- The observed failure where available
- The resulting execution behaviour

Avoid vague messages that provide no diagnostic value.

### 8.4 Cleanup

Components must clean up temporary resources they own. Cleanup should account for successful execution, failure, cancellation, and supported termination signals. Cleanup must not unintentionally remove persistent user data or diagnostic logs. Cleanup failures must not silently replace a more significant original execution failure.

## 9. Safe Re-Execution

Stratum supports safe re-execution rather than strict
desired-state reconciliation.

Implementation should account for:

- Existing packages
- Existing directories
- Existing configuration
- Previously completed operations
- User-modified resources

Avoid duplicate configuration entries. Do not overwrite existing user configuration without an established policy or explicit authorization. Inspect actual system state rather than relying exclusively on historical completion markers. Deselection of a provisioning component must not be interpreted as authorization to remove an existing installation.

## 10. Package Management

Package management operations should use shared framework functionality once that functionality is available. The bootstrapper may invoke native package management utilities directly to establish its dependencies. After APT-Fast has been established, subsequent supported package acquisition operations should use APT-Fast. Do not duplicate package management implementation across provisioning modules. Do not introduce concurrent APT or dpkg installation transactions. Concurrent package downloads are distinct from concurrent package installation. Package management failures must be reported accurately. Do not suppress package authentication failures or silently bypass repository security requirements.

## 11. Privilege Management

Follow the operational restrictions in [Security](security.md).

## 12. Configuration Management

Configuration should represent requested behaviour independently of the user interface. Provisioning modules should consume validated configuration rather than directly request interactive input. The initial configuration source is interactive component selection. Future profiles and persistent configuration files should use the same internal configuration model. Do not implement separate provisioning logic for different configuration sources. External configuration must be treated as data rather than executable shell code.

## 13. User Interface

Whiptail is the initial interactive presentation mechanism. Whiptail functionality should be encapsulated within the shared user interface library. Provisioning modules must not directly depend on Whiptail. The orchestration layer coordinates interaction and provisioning. Handle cancellation and unsuccessful dialog outcomes explicitly. Do not interpret user cancellation as successful authorization to continue. Progress reporting must reflect observed execution state. Do not fabricate completion percentages or installation results.

## 14. Logging

Log levels are:

- DEBUG
- INFO
- WARNING
- ERROR

Logging should communicate meaningful execution events. Use consistent terminology and formatting. Logs should provide sufficient context to identify the relevant component and operation.

## 15. Comments and Documentation

Write shell code for readers with intermediate shell scripting experience.
Introduce every function, including test helpers, with a short comment
describing its purpose. Explain positional arguments, output, exit status,
shared state and side effects when they matter to the caller. Keep any
ShellCheck directive between the comment and the function definition.

Explain why unfamiliar constructs are needed, especially signal traps,
file descriptors, permission checks and parsing of command output. Prefer
named steps and explicit failure checks when a long command chain would
obscure the order of operations.

Keep comments consistent with actual implementation. Update affected documentation when implementation changes documented behaviour. Do not leave misleading descriptions of unimplemented functionality.

## 16. Dependency Management

Prefer existing platform utilities and framework functionality where they adequately satisfy requirements. Agents must obtain approval before introducing new external dependencies. Avoid adding dependencies solely to reduce a small amount of straightforward implementation code.

## 17. Testability

Testing requirements are documented in [Testing](testing.md).

## 18. Formatting and Static Analysis

ShellCheck is the intended static analysis tool.

shfmt is the intended shell formatting tool.

The bootstrapper must be validated against POSIX shell syntax and applicable static analysis rules.

Bash components must be validated against Bash syntax and applicable static analysis rules.

Static analysis findings should be resolved rather than suppressed indiscriminately.

Necessary suppressions must be narrowly scoped and justified.
