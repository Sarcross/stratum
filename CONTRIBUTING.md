# Contributing to Stratum

## 1. Introduction

Stratum is maintained through a structured, agent-assisted
development workflow.

The project prioritizes architectural consistency, maintainability,
safe system modification, and verifiable implementation.

Contributions should preserve the established architectural
decisions and follow the development standards documented
within the repository.

Agent-specific operating instructions are maintained in
[AGENTS.md](AGENTS.md).

## 2. Development Governance

The following development policies establish the project's
working model.

| ID | Policy |
|---|---|
| DEV-001 | Human-approved plans followed by autonomous implementation |
| DEV-002 | Human-managed source control operations |
| DEV-003 | Implementation and tests developed together |
| DEV-004 | GitHub Issues for task tracking and repository plans for implementation context |
| DEV-005 | Documentation maintained alongside implementation |
| DEV-006 | Independent agent review followed by human approval |
| DEV-007 | WSL-based development with disposable VM integration testing |
| DEV-008 | Descriptive, long-form naming conventions |
| DEV-009 | Lightweight feature-branch development |

Development policies are distinct from architectural decisions.

Changes to development governance require human maintainer approval
but do not necessarily require a new Architecture Decision Record.

## 3. Development Environment

### 3.1 Primary Development Environment

The primary development environment is Windows Subsystem for Linux
with Visual Studio Code and Codex.

The working repository should preferably reside within the native
Linux filesystem rather than a Windows-mounted filesystem.

Example repository location:

    ~/projects/stratum

This arrangement supports Linux-native shell execution, filesystem
permissions, and consistent development tooling.

### 3.2 Integration Testing Environment

A disposable Lubuntu virtual machine serves as the primary
integration testing environment.

Virtual machine snapshots provide repeatable baseline states
for provisioning and recovery testing.

The development environment and integration testing environment
must remain conceptually separate.

The WSL development environment must not be treated as a
disposable provisioning target.

### 3.3 Development Tools

The project intends to use the following development tools:

- Git.
- POSIX-compatible shell.
- Bash.
- ShellCheck.
- shfmt.
- Bats or equivalent shell testing infrastructure.
- Visual Studio Code.
- Codex.

Tool versions and installation procedures will be established
as the validation infrastructure is implemented.

Agents must not install development dependencies without
explicit authorization.

## 4. Repository Setup

Clone the repository:

    git clone https://github.com/Sarcross/stratum.git

Enter the working directory:

    cd stratum

Recommended repository-local Git configuration:

    git config --local core.autocrlf false
    git config --local pull.ff only

The repository's `.gitattributes` file establishes the
authoritative line-ending policy.

Shell scripts and other text files use LF line endings.

## 5. Task Management

GitHub Issues are the authoritative task backlog.

Issues should identify the requested outcome, relevant context,
scope, and acceptance expectations.

Typical issue categories include:

- New functionality.
- Defect corrections.
- Documentation changes.
- Architectural improvements.
- Testing improvements.
- Release preparation.
- Maintenance activities.

Repository implementation plans provide technical context for
individual development tasks.

Plans should reference the associated GitHub Issue where one exists.

Implementation plans are not intended to duplicate the complete
GitHub Issues backlog.

## 6. Branching Strategy

Stratum uses a lightweight feature-branch workflow.

The `main` branch represents the primary integrated development
state.

Changes should normally be developed on dedicated branches and
reviewed before integration.

### 6.1 Branch Naming

| Prefix | Purpose |
|---|---|
| `feature/` | New functionality |
| `bugfix/` | Defect corrections |
| `docs/` | Documentation changes |
| `refactor/` | Internal restructuring |
| `test/` | Testing improvements |
| `chore/` | Repository maintenance |
| `release/` | Release preparation when required |

Branch names should use descriptive lowercase kebab-case.

Examples:

    feature/bootstrapper
    feature/package-management
    bugfix/archive-validation
    docs/agentic-development
    refactor/privilege-management
    test/bootstrapper-cleanup
    chore/release-packaging

Avoid unnecessarily abbreviated branch names.

### 6.2 Branch Lifecycle

The human maintainer is responsible for:

1. Updating the local primary branch.
2. Creating the appropriate working branch.
3. Reviewing implementation changes.
4. Staging and committing approved changes.
5. Pushing branches to the remote repository.
6. Creating and managing pull requests.
7. Merging approved changes.
8. Removing completed working branches where appropriate.

Agents may inspect branch and repository state but must not
perform these operations autonomously.

## 7. Implementation Planning

Significant implementation tasks require an approved plan.

An implementation plan should establish:

- Objective.
- Relevant issue.
- Applicable architectural decisions.
- Component contracts.
- Implementation scope.
- Explicit non-goals.
- Proposed implementation approach.
- Affected components.
- External dependencies.
- Risks and assumptions.
- Acceptance criteria.
- Validation requirements.

The human maintainer approves the plan before implementation begins.

Agents may prepare and revise proposed plans but must not mark
them as approved without human authorization.

An approved plan establishes the boundaries of autonomous
implementation.

Material changes to those boundaries require renewed approval.

## 8. Implementation Workflow

After approval, the implementing agent may work autonomously
within the agreed scope.

Implementation activities include:

- Writing and modifying source code.
- Developing relevant tests.
- Running permitted validation.
- Correcting implementation defects.
- Updating affected documentation.
- Recording material discoveries.
- Maintaining implementation progress.

Implementation and tests should be developed together.

Unrelated refactoring, speculative functionality, and unnecessary
dependencies should be avoided.

Implementation must follow the requirements documented in
[Development Standards](docs/development-standards.md).

## 9. Documentation Maintenance

Documentation is part of the implementation rather than a
separate optional activity.

Changes affecting documented behaviour, interfaces, requirements,
or usage should include corresponding documentation updates.

Documentation must distinguish between:

- Proposed functionality.
- Approved functionality.
- Implemented functionality.
- Validated functionality.
- Released functionality.

Accepted architectural decisions are maintained in
[Architecture Decision Records](docs/adr/index.md).

Material architectural changes require human approval.

Historical ADRs should not be silently rewritten to conceal
changes in architectural direction.

## 10. Validation

Contributions must include validation appropriate to their scope.

Validation may include:

- Shell syntax checks.
- Static analysis.
- Formatting checks.
- Unit tests.
- Mocked functional tests.
- Integration tests.
- Manual verification.

The required validation approach is documented in
[Testing](docs/testing.md).

Agents must report validation results accurately.

Unavailable tools, skipped tests, failed checks, and unverified
behaviour must be identified explicitly.

## 11. Independent Review

Completed implementation should undergo independent agent review
before final human acceptance.

The independent reviewer should inspect:

- The associated issue.
- The approved implementation plan.
- Applicable ADRs and component contracts.
- The actual implementation diff.
- Relevant tests.
- Validation evidence.
- Security implications.
- Documentation changes.

Reviewers should initially operate in a read-only capacity.

Review findings should identify:

- Severity.
- Affected file and line where applicable.
- Description of the defect or concern.
- Supporting evidence.
- Potential consequences.
- Recommended remediation where appropriate.

### 11.1 Review Severity

| Severity | Definition |
|---|---|
| P0 - Critical | Critical security exposure, destructive behaviour, or fundamental failure |
| P1 - High | Significant functional defect or architectural violation |
| P2 - Medium | Reliability, compatibility, or maintainability concern |
| P3 - Low | Minor improvement or non-blocking concern |

Unresolved P0 and P1 findings prevent acceptance.

P2 and P3 findings may be deferred with human approval and
appropriate documentation.

### 11.2 Remediation

Accepted review findings should be addressed by the implementing
agent or another authorized contributor.

Relevant validation must be repeated after remediation.

Material changes may require additional independent review.

## 12. Definition of Done

A development task is complete when all applicable requirements
have been satisfied.

- [ ] Approved implementation scope satisfied.
- [ ] Applicable architectural decisions respected.
- [ ] Development standards followed.
- [ ] Relevant tests developed alongside implementation.
- [ ] Required automated validation passed.
- [ ] Safe re-execution considered and tested where applicable.
- [ ] Affected documentation updated.
- [ ] Implementation plan updated with observed results.
- [ ] Independent review completed.
- [ ] Blocking review findings resolved.
- [ ] Required integration testing completed.
- [ ] Human approval obtained.

Requirements that do not apply to a particular task should be
identified as not applicable rather than represented as completed.

Implementation completion does not constitute final acceptance.

## 13. Commit Conventions

Commit messages should be descriptive and identify the purpose
of the change.

The following prefixes provide a consistent categorization:

| Prefix | Purpose |
|---|---|
| `feature:` | New functionality |
| `bugfix:` | Defect correction |
| `docs:` | Documentation |
| `refactor:` | Internal restructuring |
| `test:` | Testing |
| `chore:` | Maintenance |

Examples:

    feature: implement bootstrap platform validation
    bugfix: preserve provisioning exit status during cleanup
    docs: establish agentic development governance
    test: validate sudo keep-alive termination

Commit messages should describe the change rather than the
individual editing actions performed.

Commits should remain focused on coherent changes.

The human maintainer is responsible for creating commits.

## 14. Release Management

Published releases are associated with identifiable Git tags.

Release tags follow the convention:

    vMAJOR.MINOR.PATCH

Release artifacts are distributed through GitHub Releases.

The standard release artifact is:

    stratum.tar.gz

Release publication requires human authorization.

Agents may prepare release documentation, packaging changes,
and validation reports within an approved task.

Agents must not autonomously publish releases or release tags.

## 15. Security

Contributors must follow the requirements in
[Security](docs/security.md).

In particular:

- Do not commit credentials or sensitive information.
- Do not execute privileged commands without authorization.
- Do not perform real provisioning against the development host
  without authorization.
- Do not bypass package authentication or transport security.
- Preserve existing user configuration and data.
- Report security concerns explicitly.

## 16. Architectural Governance

The project's architectural overview is maintained in
[Architecture](docs/architecture.md).

Accepted architectural decisions are maintained in
[Architecture Decision Records](docs/adr/index.md).

Implementation details may evolve without requiring a new ADR
unless they materially alter an established architectural decision.

Architectural authority and final acceptance remain with the
human maintainer.
