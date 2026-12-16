# Stratum

**Modular development environment provisioning for Debian-based Linux systems.**

Stratum is a modular provisioning framework designed to simplify the installation and configuration of customizable Linux development environments. It combines a lightweight standalone bootstrapper, centralized provisioning orchestration, reusable shared libraries, and an interactive terminal interface.

## Project Status

[PLAN-0006](docs/plans/0006-simplified-bootstrap-and-setup.md) simplifies
the bootstrapper and welcome dialog for v0.1.0. Isolated tests cover
package decisions, release handling and foreground interaction. The maintainer confirmed that bootstrap reached
the release download on Lubuntu. GitHub returned HTTP 404 before the
first release was available. The [local package](tests/integration/bootstrap.md)
passed isolated handoff checks. Live dialog validation is pending.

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

Bootstrap launches `./setup.sh` without arguments from the extracted release
root as the invoking user. It reports the validated [VERSION](VERSION) on
standard error and requests one Whiptail welcome dialog through the
[UI library](lib/ui.sh). Interactive runs require coreutils `stty` to save
terminal settings and restore them on unsuccessful exit. OK completes the run. No packages or modules are
installed by the orchestrator. See [the contract](docs/contracts/orchestrator.md)
for failure and interruption statuses. Setup waits for the dialog in the
foreground. A signal sent only to the parent can wait for the dialog to close.

### Provisioning

Provisioning modules implement individual development environment installation and configuration operations. Modules use shared framework libraries for common functionality, including package management, logging, and platform detection.

## Distribution

Stratum will be distributed through GitHub Releases.

Each published release will contain a gzip-compressed tar archive with the following filename:

    stratum.tar.gz

The standalone bootstrapper requests the latest published release automatically.

## Installation

[bootstrap.sh](bootstrap.sh) is available for M2 and M4 testing. If the release archive
is unavailable, the download can stop with HTTP 404. Installed packages
remain available on retry.
Do not run it on the WSL development host. See the
[disposable Lubuntu procedure](tests/integration/bootstrap.md).

On an authorized disposable target, a standard user with a terminal and
sudo access can run `sh /path/to/bootstrap.sh` without arguments or a checkout.
The script checks Debian or Ubuntu identity, requires
native APT, dpkg and common GNU utilities, and rejects direct root execution.
Other distribution identifiers are currently unsupported.

Bootstrap can update package indexes, install dependencies including
Whiptail and leave persistent changes even if a later step fails. It reuses a protected,
administrator-managed APT-Fast executable in `/usr/local/bin` or `/usr/bin` and leaves its configuration alone.
Otherwise it installs the [pinned executable](docs/plans/0002-bootstrapper.md#92-external-dependencies)
in `/usr/local/bin` with `/etc/apt-fast.conf` and a private `/var/cache/apt-fast-stratum`.
Resolve conflicting installations or unsafe permissions before retrying. Preserve
existing user files and never remove active package manager locks.

Stratum trusts the administrator's authenticated APT sources and existing
APT-Fast configuration. This can include third-party repositories.
After sudo authentication, Stratum requests missing packages automatically,
allows necessary dependency upgrades and forbids removals. It never
requests a general upgrade. If background refresh fails, Stratum warns
and continues unprivileged work. A denied administrative command stops the run.

On detected Ubuntu VirtualBox guests, bootstrap
installs `virtualbox-guest-utils` and `virtualbox-guest-x11` before downloading
Stratum. It preserves existing Oracle ISO installations under
`/opt/VBoxGuestAdditions-*`. Guest packages remain installed if GitHub returns
404 because the latest release or its archive is missing.

Restart the guest if needed. In the VirtualBox VM window, choose
**Devices → Shared Clipboard** and select the required direction. Enable
clipboard file transfers where supported, or configure a shared folder.
The bootstrapper leaves host settings and group membership unchanged.
See [VirtualBox Guest Additions](https://docs.oracle.com/en/virtualization/virtualbox/7.2/user/guestadditions.html).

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
