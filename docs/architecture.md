# Stratum Architecture

## 1. Introduction

Stratum is a modular development environment provisioning framework
for Debian-based Linux systems.

The framework is designed to operate on minimally provisioned
systems while providing a structured, extensible, and maintainable
mechanism for installing and configuring development environments.

This document describes the architectural structure, component
responsibilities, execution lifecycle, and design constraints
of Stratum.

Significant architectural decisions are documented separately in
the [Architecture Decision Records](adr/index.md).

This document describes the intended architecture. Individual
components may not yet be implemented.

## 2. Architectural Objectives

The architecture is intended to achieve the following objectives:

- Minimize initial system dependencies.
- Separate bootstrap infrastructure from provisioning logic.
- Maintain clear component responsibilities.
- Centralize reusable functionality.
- Support interactive environment customization.
- Enable safe re-execution.
- Minimize unnecessary administrative privileges.
- Simplify release distribution.
- Accommodate future unattended execution.
- Avoid unnecessary implementation complexity.

## 3. Architectural Constraints

Stratum operates under the following architectural constraints:

| Concern | Constraint |
|---|---|
| Target platforms | Debian-based Linux distributions |
| Bootstrap language | POSIX-compatible shell |
| Provisioning language | Bash |
| Package management | APT ecosystem |
| Package acquisition | APT-Fast and aria2 |
| Terminal interface | Whiptail |
| Privilege management | Targeted sudo |
| Source control | Git |
| Hosting | GitHub |
| Release distribution | GitHub Releases |
| Archive format | tar.gz |
| Release selection | Latest published release |
| Re-execution | Safe re-execution |
| Release validation | HTTPS and structural validation |

Support for unrelated Linux distribution families is outside the
initial project scope.

## 4. Architectural Overview

Stratum consists of three primary architectural layers:

1. Bootstrap.
2. Orchestration.
3. Provisioning.

Shared libraries provide reusable functionality to the
orchestration and provisioning layers.

Configuration and validation mechanisms coordinate the requested
environment and its resulting execution.

```mermaid
flowchart TD
    A[Target System] --> B[Bootstrapper]
    B --> C[Latest Release Artifact]
    C --> D[Provisioning Orchestrator]

    E[Whiptail Interface] --> F[Configuration Model]
    F --> D

    D --> G[Shared Libraries]
    D --> H[Provisioning Modules]

    H --> G
    H --> I[Verification]
    I --> J[Execution Summary]
```

## 5. Repository Structure

The intended repository structure is shown below.

Directories and files will be introduced incrementally as their
associated functionality is implemented.

```text
stratum/
├── .gitattributes
├── .gitignore
├── LICENSE
├── README.md
├── VERSION
├── bootstrap.sh
├── setup.sh
│
├── docs/
│   ├── architecture.md
│   └── adr/
│       └── index.md
│
├── config/
│   └── defaults.conf
│
├── lib/
│   ├── common.sh
│   ├── logging.sh
│   ├── platform.sh
│   ├── packages.sh
│   └── ui.sh
│
├── modules/
├── assets/
├── tests/
├── tools/
│
└── .github/
    └── workflows/
```

### 5.1 Root Directory

The repository root contains the primary execution entry points,
project metadata, version information, and public documentation.

### 5.2 Documentation

The `docs/` directory contains technical documentation and
architectural decision records.

### 5.3 Configuration

The `config/` directory contains framework defaults and future
predefined environment profiles.

### 5.4 Shared Libraries

The `lib/` directory contains reusable framework functionality.

### 5.5 Provisioning Modules

The `modules/` directory contains functional installation and
configuration components.

### 5.6 Assets

The `assets/` directory contains static resources required by
provisioning modules.

### 5.7 Tests

The `tests/` directory contains automated validation and
integration tests.

### 5.8 Tools

The `tools/` directory contains development, validation, and
release packaging utilities.

### 5.9 GitHub Workflows

The `.github/workflows/` directory contains automated validation
and release publication workflows.

## 6. Bootstrap Layer

### 6.1 Responsibilities

The bootstrap layer establishes the minimum execution environment
required by the provisioning framework.

The bootstrapper is distributed as a standalone script:

    bootstrap.sh

It must remain executable without requiring the remainder of the
Stratum repository.

### 6.2 Compatibility

The bootstrapper uses POSIX-compatible shell syntax.

Its interpreter declaration is:

    #!/bin/sh

The bootstrapper must not require Bash-specific functionality
before Bash availability has been established.

### 6.3 Execution Lifecycle

The bootstrap process consists of the following stages:

1. Validate the target platform.
2. Validate execution prerequisites.
3. Establish temporary sudo authorization.
4. Start the sudo authorization keep-alive mechanism.
5. Refresh package indexes where required.
6. Install missing bootstrap dependencies.
7. Reuse administrator-managed APT-Fast or install the pinned version.
8. Ensure Whiptail is available and establish Guest Additions on detected Ubuntu VirtualBox guests.
9. Retrieve the latest published Stratum release.
10. Validate the downloaded archive.
11. Extract the archive into a private temporary directory.
12. Validate the provisioning entry point.
13. Run setup.sh synchronously in the foreground.
14. Capture the provisioning exit status.
15. Clean up temporary resources.
16. Terminate with the appropriate exit status.

```mermaid
flowchart TD
    A[Start Bootstrap] --> B[Platform Validation]
    B --> C[Sudo Authentication]
    C --> D[Start Authorization Keep-Alive]
    D --> E[Install Missing Dependencies]
    E --> F[Reuse or install APT-Fast]
    F --> G[Prepare Whiptail and applicable guest utilities]
    G --> H[Download Latest Release]
    H --> I[Validate Archive]
    I --> J[Extract Archive]
    J --> K[Run setup.sh in foreground]
    K --> L[Capture Exit Status]
    L --> M[Cleanup]
    M --> N[Exit]
```

Any fatal bootstrap failure must prevent subsequent provisioning
execution and trigger applicable cleanup operations.

### 6.4 Bootstrap Dependencies

The bootstrapper may establish the following dependencies where
required:

| Dependency | Purpose |
|---|---|
| POSIX shell | Bootstrap execution |
| sudo | Administrative operations |
| apt-get | Initial package installation |
| bash | Provisioning framework execution |
| curl | Release artifact retrieval |
| ca-certificates | HTTPS certificate validation |
| tar | Archive handling |
| gzip | Archive decompression |
| coreutils | Standard system utilities |
| aria2 | Concurrent package downloads |
| apt-fast | Accelerated package acquisition |
| whiptail | Terminal user interface |
| virtualbox-guest-utils, virtualbox-guest-x11 | [Ubuntu VirtualBox guest integration](adr/0016-virtualbox-guest-additions.md) |

[ADR-017](adr/0017-host-package-policy.md) governs package selection and trust. The [release record](../tests/integration/bootstrap.md#follow-up-record)
documents v0.1.0 acceptance and validation.

Git, Python, Node.js, and other development runtimes are not
initial bootstrap requirements.

### 6.5 Bootstrap Boundaries

The bootstrapper must not perform general development environment
provisioning.

It must not select development components, install language
runtimes, configure development editors, or perform unrelated
system upgrades.

These responsibilities belong to the provisioning framework.

## 7. Orchestration Layer

### 7.1 Entry Point

The provisioning framework is launched through:

    setup.sh

The orchestration layer coordinates the provisioning lifecycle
after the bootstrap environment has been established. For v0.1.0, it reads
the first version line and calls one foreground welcome dialog through
the UI library. It restores terminal settings on failure. Component
selection and provisioning remain future work.

### 7.2 Responsibilities

The orchestration layer is responsible for:

- Initializing shared libraries.
- Loading framework defaults.
- Identifying the framework version.
- Presenting the interactive interface.
- Collecting component selections.
- Validating configuration.
- Coordinating module dependencies.
- Establishing execution order.
- Executing selected provisioning modules.
- Handling provisioning failures.
- Coordinating verification.
- Presenting an execution summary.
- Returning an appropriate exit status.

### 7.3 Execution Context

The orchestration layer executes under the invoking user's account.

Administrative privileges are requested only for operations
that require them.

The orchestration layer must not assume that every operation
requires root access.

## 8. Shared Libraries

Shared libraries provide common functionality to avoid duplication
across the framework.

### 8.1 Common Library

    lib/common.sh

Provides general-purpose framework functionality.

Potential responsibilities include:

- Common validation.
- Path resolution.
- Shared utility functions.
- Command availability checks.
- Framework initialization helpers.

### 8.2 Logging Library

    lib/logging.sh

Provides centralized logging functionality.

Potential responsibilities include:

- Informational messages.
- Warning messages.
- Error messages.
- Diagnostic output.
- Persistent execution logs.

### 8.3 Platform Library

    lib/platform.sh

Provides platform detection and compatibility functionality.

Potential responsibilities include:

- Operating system identification.
- Distribution family detection.
- Distribution release detection.
- CPU architecture detection.
- Platform compatibility validation.

### 8.4 Package Management Library

    lib/packages.sh

Provides centralized package management functionality.

Potential responsibilities include:

- Package availability checks.
- Installed package detection.
- Package index refresh.
- Package installation.
- APT-Fast integration.
- Package management error handling.

Provisioning modules should use the shared package management
library rather than duplicate package installation logic.

### 8.5 User Interface Library

    lib/ui.sh

Provides a shared abstraction over Whiptail.

Potential responsibilities include:

- Informational dialogs.
- Confirmation dialogs.
- Input dialogs.
- Selection menus.
- Component checklists.
- Progress indicators.
- Error dialogs.
- Execution summaries.

Provisioning modules should not directly depend on Whiptail.

## 9. Provisioning Layer

### 9.1 Module Responsibilities

Provisioning modules implement specific development environment
installation or configuration operations.

Examples of potential module categories include:

- System utilities.
- Build toolchains.
- Language runtimes.
- Development editors.
- Container tooling.
- Database tooling.
- User environment configuration.

Specific module definitions will be established incrementally.

### 9.2 Module Boundaries

Each module should have a clearly defined functional responsibility.

Modules should:

- Use shared framework functionality.
- Minimize coupling to unrelated modules.
- Declare or otherwise expose relevant dependencies.
- Report execution failures.
- Support safe re-execution.
- Avoid unnecessary privilege escalation.
- Remain independent of the presentation mechanism.

The exact module interface and dependency representation will
be defined during implementation.

### 9.3 Safe Re-Execution

Provisioning modules must support safe re-execution as established
by ADR-006.

Repeated execution must not duplicate managed configuration,
corrupt existing installations, or unintentionally destroy
user data.

Modules should inspect actual system state where appropriate.

Strict desired-state reconciliation is not required.

## 10. Configuration Architecture

### 10.1 Unified Configuration Model

Stratum will maintain an internal representation of the requested
development environment.

The configuration model will remain independent of the mechanism
used to populate it.

The initial implementation will populate configuration through
interactive component selection.

Future implementations may populate the same model through
predefined profiles or persistent configuration files.

```mermaid
flowchart TD
    A[Interactive Selection] --> D[Configuration Model]
    B[Predefined Profiles - Future] -.-> D
    C[Configuration Files - Future] -.-> D

    D --> E[Configuration Validation]
    E --> F[Provisioning Orchestrator]
    F --> G[Selected Modules]
```

### 10.2 Interactive Configuration

Whiptail provides the initial interactive configuration interface.

The interface collects component selections and associated
configuration parameters.

The resulting configuration is validated before provisioning
operations are executed.

### 10.3 Predefined Profiles

Predefined profiles are a future capability.

Profiles will represent predefined instances of the same
configuration model used by interactive selection.

Profiles must not introduce a separate provisioning mechanism.

### 10.4 Persistent Configuration

Persistent configuration import and export are future capabilities.

Configuration files should contain declarative values rather
than executable shell code.

External configuration must be parsed and validated before use.

### 10.5 Unattended Execution

Unattended provisioning is outside the initial implementation
scope.

The configuration and orchestration architecture must accommodate
future unattended execution without requiring substantial changes
to provisioning modules.

## 11. Package Management

### 11.1 Native Package Management

Stratum uses the Debian APT package management ecosystem.

The bootstrapper uses native package management utilities to
establish its initial dependencies.

### 11.2 Accelerated Package Acquisition

Bootstrap trusts the host’s authenticated APT configuration, forbids removals and allows necessary dependency upgrades. It reuses an existing administrator-managed APT-Fast or installs and configures the approved version.

APT-Fast uses aria2 to support concurrent package acquisition
while retaining apt-get as the underlying package manager.

Subsequent package installation operations managed by Stratum
should use APT-Fast where supported.

Native APT functionality remains available for operations that
do not require or support APT-Fast.

### 11.3 Package Management Boundaries

Stratum must not:

- Replace native APT executables.
- Globally alias APT commands to APT-Fast.
- Introduce incompatible package repositories.
- Bypass normal package authentication.
- Run concurrent package installation transactions that
  interfere with APT or dpkg locking.

Concurrent package acquisition must not be confused with
concurrent package installation.

## 12. Privilege Management

### 12.1 Standard User Execution

Stratum executes under a standard user account with access
to sudo.

User-specific installation and configuration operations execute
under the invoking user's account.

### 12.2 Administrative Operations

Administrative privileges are requested explicitly for operations
that require them.

Examples include:

- System package installation.
- System-wide configuration changes.
- System service management.
- Installation of system-wide executables.

### 12.3 Authorization Lifecycle

The bootstrapper establishes temporary sudo authorization
through an initial authentication operation.

A background keep-alive mechanism refreshes cached authorization
during bootstrap and provisioning execution.

Bootstrap owns the helper. Refresh failures produce a warning. Each administrative command uses noninteractive sudo and stops the workflow on denial.

The mechanism must terminate when execution completes, fails,
or is interrupted.

Stratum must not store user credentials or permanently modify
sudo authorization policy.

The implementation must respect existing system security policies.

## 13. Release Architecture

### 13.1 Versioning

Stratum uses identifiable release versions.

The framework version is recorded in the root-level `VERSION`
file.

Published release tags use the following convention:

    vMAJOR.MINOR.PATCH

The initial release target is:

    v0.1.0

### 13.2 Packaging

Published releases use the gzip-compressed tar archive format.

The standard artifact filename is:

    stratum.tar.gz

The archive contains the files required to execute the
provisioning framework.

The release packaging process must preserve required directory
relationships and executable permissions.

### 13.3 Publication

Release artifacts are published through GitHub Releases.

Release packaging and publication should be automated through
GitHub Actions as the project matures.

### 13.4 Retrieval

The bootstrapper retrieves the latest published release through
a stable GitHub Releases endpoint.

The intended endpoint is:

    https://github.com/Sarcross/stratum/releases/latest/download/stratum.tar.gz

Historical release selection is not supported by the bootstrapper.

### 13.5 Validation

Release artifacts are retrieved over HTTPS with certificate
validation enabled.

The bootstrapper must validate download success, archive
readability, extraction safety, and the expected framework
entry point before execution.

Cryptographic signatures, independently published checksums,
and artifact attestations are deferred.

### 13.6 Release Lifecycle

```mermaid
flowchart TD
    A[Source Changes] --> B[Validation]
    B --> C[Release Tag]
    C --> D[Package Framework]
    D --> E[Publish GitHub Release]
    E --> F[Latest Release Endpoint]
    F --> G[Bootstrapper]
    G --> H[Provisioning Framework]
```

## 14. Error Handling and Cleanup

### 14.1 Error Propagation

Framework components must communicate execution failures through
appropriate exit statuses.

Fatal bootstrap failures must prevent provisioning execution.

The bootstrapper must propagate the provisioning framework's
ordinary exit status. On interruption return nonzero after foreground work settles. A signal sent only to the parent may wait for that work to finish.

### 14.2 Temporary Resources

Temporary resources should be created within private working
directories.

Temporary resources may include:

- Downloaded release archives.
- Extracted framework files.
- Intermediate bootstrap files.
- Temporary execution data.

### 14.3 Cleanup

Cleanup operations must account for:

- Successful execution.
- Fatal execution failures.
- User cancellation.
- Supported termination signals.

Cleanup must terminate the sudo authorization keep-alive process
and remove temporary resources owned by the current execution.

Persistent diagnostic logs should not be unintentionally removed
during temporary resource cleanup.

## 15. Logging and Diagnostics

Stratum will provide centralized logging functionality.

Logging should support:

- Framework version identification.
- Platform identification.
- Bootstrap execution stages.
- Provisioning module execution.
- Informational messages.
- Warning messages.
- Error messages.
- Execution outcomes.

Logs must not contain user passwords, authentication credentials,
or other sensitive information.

Persistent log locations, retention policies, and diagnostic
verbosity will be established during implementation.

## 16. Testing and Validation

### 16.1 Static Analysis

Shell scripts should be subjected to static analysis using
appropriate shell validation tools, including ShellCheck.

The bootstrapper must be validated against its POSIX shell
compatibility requirements.

### 16.2 Functional Testing

Functional testing should validate individual framework
components and their expected behaviour.

### 16.3 Integration Testing

Integration testing should validate the complete bootstrap
and provisioning execution lifecycle.

The primary integration testing environment is a Lubuntu
virtual machine.

Virtual machine snapshots provide a repeatable baseline for
testing provisioning operations.

### 16.4 Re-Execution Testing

Testing must include repeated execution against previously
provisioned systems.

Re-execution testing should verify that managed configuration
is not duplicated and existing installations remain usable.

### 16.5 Failure Testing

Testing should account for representative failure conditions,
including:

- Missing dependencies.
- Unsupported platforms.
- Insufficient administrative privileges.
- Network interruptions.
- Download failures.
- Invalid release archives.
- Provisioning module failures.
- User cancellation.
- Execution interruption.

## 17. Development Conventions

The following conventions provide the initial foundation for
consistent implementation.

| Concern | Convention |
|---|---|
| Text encoding | UTF-8 |
| Line endings | LF |
| Indentation | Four spaces |
| File naming | Lowercase kebab-case |
| Function naming | snake_case |
| Local variables | snake_case |
| Constants | UPPER_SNAKE_CASE |
| Framework environment variables | STRATUM_* |
| Bootstrap interpreter | /bin/sh |
| Framework interpreter | /usr/bin/env bash |
| Success exit status | 0 |
| Failure exit status | Nonzero |
| Static analysis | ShellCheck |

Detailed implementation conventions may be refined as the
framework develops.

## 18. Initial Implementation Scope

The initial release establishes a proof of architecture.

The v0.1.0 implementation is intended to validate:

- Repository foundation.
- Standalone bootstrap execution.
- Platform validation.
- Temporary sudo authorization.
- Bootstrap dependency installation.
- APT-Fast installation and configuration.
- Whiptail availability.
- Latest release retrieval.
- Archive validation and extraction.
- Provisioning entry-point execution.
- Whiptail welcome dialog only.
- Cleanup and exit status propagation.
- Safe re-execution.

General development environment provisioning is not required
for the initial proof-of-architecture release.

## 19. Future Extensions

The architecture accommodates future capabilities including:

- Additional provisioning modules.
- Predefined environment profiles.
- Persistent configuration import and export.
- Unattended provisioning.
- Expanded Debian-based platform validation.
- Automated integration testing.
- Enhanced release integrity verification.
- Additional diagnostic and reporting capabilities.

Future extensions should preserve the established separation
between bootstrap, orchestration, configuration, presentation,
and provisioning responsibilities.

## 20. Architecture Governance

Significant architectural decisions are maintained in the
[Architecture Decision Records](adr/index.md).

Changes to accepted architectural decisions should be documented
through new ADRs that reference and supersede previous decisions
where appropriate.

Implementation details may evolve without requiring new ADRs
unless they materially alter an established architectural
decision.
