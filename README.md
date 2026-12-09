# Stratum

**Modular development environment provisioning for Debian-based Linux systems.**

Stratum is a modular provisioning framework designed to simplify the
installation and configuration of customizable Linux development
environments.

It combines a lightweight standalone bootstrapper, centralized
provisioning orchestration, reusable shared libraries, and an
interactive terminal interface.

## Project Status

Stratum is currently in early development.

The initial release, v0.1.0, will establish and validate the
fundamental architecture, bootstrap process, release distribution
mechanism, and provisioning execution lifecycle.

Development environment provisioning modules will be introduced
incrementally after the underlying framework has been established.

Stratum is not currently considered production-ready.

## Objectives

Stratum is designed around the following objectives:

- Minimize initial system prerequisites.
- Simplify development environment provisioning.
- Provide interactive component selection.
- Support safe re-execution.
- Maintain separation between provisioning responsibilities.
- Accelerate system package acquisition.
- Minimize unnecessary administrative privilege escalation.
- Provide a consistent release distribution mechanism.
- Accommodate future unattended provisioning.

## Supported Platforms

Stratum exclusively targets Debian-based Linux distributions.

The initial development and validation environment is Lubuntu.

Potential target distributions include:

- Debian
- Ubuntu
- Lubuntu
- Kubuntu
- Xubuntu
- Linux Mint
- Other compatible Debian-based distributions

Compatibility with individual distributions and releases will be
established through testing.

Inclusion in the Debian distribution family does not automatically
guarantee compatibility with Stratum.

## Architecture

Stratum is organized into three primary architectural layers.

### Bootstrap

The standalone bootstrapper prepares the minimum environment
required to execute the provisioning framework.

Its responsibilities include:

- Platform validation.
- Temporary sudo authorization.
- Bootstrap dependency installation.
- APT-Fast installation and configuration.
- Whiptail installation.
- Latest release retrieval.
- Archive validation and extraction.
- Provisioning framework execution.
- Temporary resource cleanup.

### Orchestration

The orchestration layer coordinates the provisioning lifecycle.

Its responsibilities include:

- Interactive component selection.
- Configuration validation.
- Module selection and execution.
- Dependency coordination.
- Logging and error handling.
- Execution summaries.

### Provisioning

Provisioning modules implement individual development environment
installation and configuration operations.

Modules use shared framework libraries for common functionality,
including package management, logging, and platform detection.

## Planned Capabilities

The following capabilities are planned for incremental implementation:

- Core system and development utilities.
- Build toolchains.
- Language runtimes.
- Development editors and tools.
- Container tooling.
- User environment configuration.
- Installation verification.
- Predefined environment profiles.
- Persistent configuration import and export.
- Unattended provisioning.

Specific tools and supported configurations will be determined
during development.

## Distribution

Stratum will be distributed through GitHub Releases.

Each published release will contain a gzip-compressed tar archive
with the following filename:

    stratum.tar.gz

The standalone bootstrapper will retrieve the latest published
release automatically.

Historical release selection will not be exposed through the
standard bootstrap process.

## Installation

Installation instructions will be provided once the initial
bootstrap implementation and release distribution mechanism
have been validated.

No supported installation procedure is currently available.

## Security

Stratum is designed to execute under a standard user account
with access to sudo.

Administrative privileges will be requested only for operations
that require them.

The framework will not store user passwords or permanently modify
sudo authorization policy to facilitate provisioning.

Release artifacts will be retrieved over HTTPS and subjected to
structural validation before execution.

Users should review provisioning scripts before executing them
on systems containing important data or sensitive information.

## Development

Stratum uses a multi-script shell architecture.

The bootstrapper is implemented using POSIX-compatible shell
syntax. The provisioning framework may use Bash-specific
functionality.

Development conventions include:

- UTF-8 text encoding.
- LF line endings.
- Descriptive function and variable names.
- Explicit error handling.
- Shared libraries for reusable functionality.
- Safe re-execution of provisioning operations.
- Static analysis and integration testing.

## Documentation

Additional project documentation is available in the following
locations:

### Architecture

- [Architecture Overview](docs/architecture.md)
- [Architecture Decision Records](docs/adr/index.md)
- [Component Contracts](docs/contracts/index.md)

### Development

- [Development Roadmap](docs/roadmap.md)
- [Contribution Guidelines](CONTRIBUTING.md)
- [Development Standards](docs/development-standards.md)
- [Implementation Plans](docs/plans/index.md)
- [Testing](docs/testing.md)
- [Security](docs/security.md)

### Agent-Assisted Development

- [Agent Instructions](AGENTS.md)
- [Agentic Development Workflow](docs/workflows/agentic-development.md)
- [Reusable Agent Prompts](docs/workflows/prompts.md)

Architecture Decision Records document significant architectural
decisions and their consequences.

Component contracts establish required component behaviour.

Implementation plans establish approved task scope, technical
approach, implementation progress, and validation evidence.

## Roadmap

### v0.1.0 - Proof of Architecture

- Repository foundation.
- Architecture documentation.
- Standalone bootstrapper.
- Temporary sudo authorization lifecycle.
- APT-Fast installation and configuration.
- Whiptail installation.
- Release retrieval and extraction.
- Provisioning framework entry point.
- Initial terminal interface.
- Cleanup and error handling.
- Safe re-execution validation.

### Future Releases

- Shared framework libraries.
- Provisioning orchestration.
- Development environment modules.
- Configuration profiles.
- Unattended execution.
- Expanded platform compatibility testing.

## Contributing

Stratum is maintained through a structured, agent-assisted
development workflow.

Contributors should follow the
[Contribution Guidelines](CONTRIBUTING.md),
[Development Standards](docs/development-standards.md),
and applicable repository instructions.

GitHub Issues are used for task tracking.

Significant implementation work requires an approved
implementation plan and appropriate validation.

Final implementation acceptance remains the responsibility
of the human maintainer.

## License

Stratum is distributed under the MIT License.

See [LICENSE](LICENSE) for details.
