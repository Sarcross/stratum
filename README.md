# Stratum

**Modular development environment provisioning for Debian-based Linux systems.**

Stratum is a modular provisioning framework designed to simplify the installation and configuration of customizable Linux development environments. It combines a lightweight standalone bootstrapper, centralized provisioning orchestration, reusable shared libraries, and an interactive terminal interface.

## Project Status

Stratum is currently in early development. The initial release, v0.1.0, will establish and validate the fundamental architecture, bootstrap process, release distribution mechanism, and provisioning execution lifecycle.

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

Inclusion in the Debian distribution family does not automatically guarantee compatibility with Stratum.

## Architecture

Stratum is organized into three primary architectural layers.

### Bootstrap

The standalone bootstrapper prepares the minimum environment required to execute the provisioning framework.

### Orchestration

The orchestration layer coordinates the provisioning lifecycle.

### Provisioning

Provisioning modules implement individual development environment installation and configuration operations. Modules use shared framework libraries for common functionality, including package management, logging, and platform detection.

## Distribution

Stratum will be distributed through GitHub Releases.

Each published release will contain a gzip-compressed tar archive with the following filename:

    stratum.tar.gz

The standalone bootstrapper will retrieve the latest published release automatically.

## Installation

A development version of [bootstrap.sh](bootstrap.sh) is available for M2
testing. Live provisioning and release distribution remain unvalidated.
Do not run it on the WSL development host. See the
[disposable Lubuntu procedure](tests/integration/bootstrap.md).

On an authorized disposable target, a standard user with a terminal and
sudo access can run `sh /path/to/bootstrap.sh` without arguments or a checkout.
The script checks Debian or Ubuntu identity and release metadata, requires
native APT, dpkg and common GNU utilities, and rejects direct root execution.
Other distribution identifiers are currently unsupported.

Bootstrap can update package indexes, install dependencies including
Whiptail and leave persistent changes even if a later step fails. It installs
a [pinned APT-Fast executable](docs/plans/0002-bootstrapper.md#92-external-dependencies)
at `/usr/local/bin/apt-fast`, with `/etc/apt-fast.conf` and a private
`/var/cache/apt-fast-stratum/` directory. Updates require explicit review.
Existing third-party repositories, unrecognized configurations, conflicting
binaries and interrupted package operations can prevent startup. Inspect
the reported stage and resolve conflicts manually before retrying. Preserve
existing user files and never remove active package manager locks.

The latest GitHub release is checked over HTTPS and inspected structurally.
These checks do not independently authenticate the publisher. A missing
or invalid release stops provisioning. The framework runs as the invoking
user and its exit status is preserved. Check stderr for separate cleanup
warnings. Temporary authorization refresh ends with the run. Host sudo
policy determines how long cached credentials remain valid.

## Documentation

Additional project documentation is available in the following locations:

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
- [Codex Skill Catalogue](docs/workflows/prompts.md)

## Contributing

Stratum is maintained through a structured, agent-assisted
development workflow.

Contributors should follow the [Contribution Guidelines](CONTRIBUTING.md), [Development Standards](docs/development-standards.md), and applicable repository instructions.

## License

Stratum is distributed under the MIT License.

See [LICENSE](LICENSE) for details.
