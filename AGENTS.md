# Stratum Agent Instructions

## 1. Project Overview

Stratum is a modular development environment provisioning framework
for Debian-based Linux systems.

The framework consists of a lightweight standalone bootstrapper,
centralized provisioning orchestration, shared libraries, and
functional provisioning modules.

Stratum is designed to support minimally provisioned systems,
interactive component selection, safe re-execution, accelerated
package acquisition, and minimal privilege escalation.

The project is maintained through an agent-assisted development
workflow with human architectural authority and final approval.

## 2. Repository Context

The repository is the authoritative source of project context.

Do not assume access to previous conversations, undocumented
decisions, or the reasoning of previous agents.

Before undertaking a task:

1. Read this file and any applicable nested agent instructions.
2. Inspect the current repository state.
3. Identify the relevant GitHub Issue and implementation plan,
   where available.
4. Read the documentation relevant to the assigned task.
5. Inspect existing implementation and tests.
6. Identify ambiguities, conflicts, and missing requirements.

Do not read unrelated documentation indiscriminately. Retrieve
additional context as required by the task.

### Authoritative Documentation

| Document | Responsibility |
|---|---|
| `README.md` | Project purpose and public capabilities |
| `CONTRIBUTING.md` | Development governance and workflow |
| `docs/architecture.md` | Architectural structure and responsibilities |
| `docs/adr/index.md` | Accepted architectural decisions |
| `docs/development-standards.md` | Implementation conventions |
| `docs/security.md` | Security requirements and execution boundaries |
| `docs/testing.md` | Testing and validation requirements |
| `docs/roadmap.md` | Milestones and release objectives |
| `docs/contracts/` | Component interfaces and behavioural requirements |
| `docs/plans/` | Approved implementation plans and progress |
| `docs/workflows/agentic-development.md` | Operational agent-assisted development workflow |
| `docs/workflows/prompts.md` | Reusable agent task prompts |

Some documentation or components may not yet exist during early
project development.

Do not invent the contents of missing documents.

### Resolving Conflicts

Accepted ADRs govern architectural decisions.

Component contracts govern component behaviour within those
architectural constraints.

Approved implementation plans govern the scope and approach of
individual development tasks.

Existing source code and tests provide evidence of implemented
behaviour but do not automatically supersede documented requirements.

If authoritative sources conflict, report the inconsistency and
request clarification before making a material decision.

## 3. Architectural Constraints

Preserve the following established architectural decisions:

- Multi-script modular architecture.
- Lightweight standalone bootstrapper.
- POSIX-compatible bootstrap shell.
- Debian-based target distributions.
- Versioned GitHub release artifacts.
- Latest-only bootstrap release retrieval.
- Gzip-compressed tar archive distribution.
- APT-Fast package acquisition backed by apt-get and aria2.
- Whiptail terminal interface.
- Safe re-execution rather than strict desired-state reconciliation.
- Interactive component selection with an extensible configuration model.
- Standard user execution with targeted sudo.
- Temporary sudo authorization and keep-alive.
- HTTPS transport and structural archive validation.

Consult the applicable ADRs before modifying behaviour associated
with these decisions.

Do not modify, supersede, or reinterpret accepted architectural
decisions without explicit human approval.

## 4. Development Workflow

Stratum uses human-approved implementation plans followed by
autonomous implementation within the approved scope.

### Planning

Before implementing a new task:

- Identify relevant requirements and architectural constraints.
- Inspect existing code and tests.
- Identify affected components and files.
- Propose an implementation approach.
- Identify dependencies, risks, and assumptions.
- Define acceptance criteria and validation requirements.
- Prepare or update the applicable implementation plan.

Wait for human approval before beginning implementation.

If an applicable implementation plan has already been approved,
do not request redundant approval unless material changes are needed.

### Implementation

After approval:

- Implement the approved scope autonomously.
- Develop implementation and tests together.
- Follow established repository conventions.
- Reuse existing functionality where appropriate.
- Correct defects within the approved scope.
- Update affected documentation.
- Record material discoveries and validation results in the plan.

Do not introduce unrelated features or speculative abstractions.

If implementation requires a material change to the approved
approach, stop the affected work and request clarification.

### Review

Implementation must be followed by independent agent review
and human approval.

When acting as an independent reviewer:

- Inspect the approved plan and actual implementation diff.
- Verify architectural and security compliance.
- Examine relevant tests and validation evidence.
- Report actionable findings with file and line references.
- Do not modify implementation files unless explicitly authorized.

The implementing agent must not represent its own review as
independent review.

## 5. Authorization Boundaries

The following operations are permitted within an approved task:

- Reading repository files.
- Inspecting Git status, history, and diffs.
- Editing relevant implementation files.
- Creating and modifying relevant tests.
- Updating affected documentation.
- Running non-destructive local validation.
- Running isolated tests using controlled test doubles.

Explicit approval is required before:

- Expanding the approved implementation scope.
- Introducing new external dependencies.
- Changing accepted architectural decisions.
- Executing privileged commands.
- Installing or removing system packages.
- Executing actual provisioning operations.
- Modifying host operating system configuration.
- Performing external write operations.
- Creating or modifying GitHub Issues or pull requests.

Approval of implementation does not imply approval of privileged
execution or external system modifications.

Repository instructions do not override tool permissions,
sandbox restrictions, or operating system security policies.

## 6. Source Control

Source control operations are human-managed.

Agents may inspect repository state but must not autonomously:

- Create, switch, rename, or delete branches.
- Stage or unstage files.
- Create, amend, or remove commits.
- Reset or restore user changes.
- Rebase or merge branches.
- Push changes to remote repositories.
- Create or publish release tags.
- Publish release artifacts.

Preserve existing user changes.

Do not overwrite unrelated modifications or use destructive Git
operations to obtain a clean working tree.

Report source control conflicts and unexpected repository state
when they materially affect the assigned task.

## 7. Implementation Standards

Follow `docs/development-standards.md`.

In particular:

- Prefer descriptive, long-form identifiers.
- Use POSIX-compatible syntax in the bootstrapper.
- Use Bash where permitted by the provisioning framework.
- Maintain UTF-8 encoding and LF line endings.
- Keep functions focused on clearly defined responsibilities.
- Validate external inputs and command outcomes.
- Avoid unnecessary privilege escalation.
- Support safe re-execution.
- Keep presentation logic separate from provisioning logic.

Do not introduce new architectural layers or dependencies merely
to anticipate hypothetical future requirements.

## 8. Execution Environment

The primary development environment is Windows Subsystem for Linux.

The disposable Lubuntu virtual machine is the primary integration
testing environment.

WSL must not be treated as a disposable provisioning target.

Do not execute actual provisioning against the development
environment without explicit human authorization.

Use isolated tests and controlled test doubles for privileged
or externally destructive operations.

Follow the requirements in `docs/security.md`.

## 9. Testing and Validation

Develop tests alongside implementation.

Follow `docs/testing.md` and the applicable implementation plan.

Run relevant available validation before reporting implementation
completion.

Distinguish between:

- Syntax validation.
- Static analysis.
- Unit testing.
- Mocked functional testing.
- Integration testing.
- Independent review.
- Human acceptance.

Do not claim that a test passed unless it was actually executed
and produced a successful result.

Report unavailable tools, skipped tests, failed checks, and
environmental limitations explicitly.

Do not install missing validation tools without authorization.

## 10. Documentation Maintenance

Update documentation affected by the approved implementation.

Maintain consistency between implementation, contracts, plans,
and public documentation.

Do not document planned functionality as implemented.

Do not mark architectural decisions as accepted or implementation
plans as approved on behalf of the human maintainer.

Do not silently remove historical architectural context.

Significant architectural changes require human approval and
appropriate ADR documentation.

## 11. Completion Reporting

At the end of an implementation task, report:

- Implementation summary.
- Files created or modified.
- Material implementation decisions.
- Tests and validation actually performed.
- Validation results.
- Known limitations.
- Unresolved issues.
- Deferred or excluded work.
- Remaining review and acceptance requirements.

Identify assumptions and deviations from the approved plan.

Do not represent implementation completion as final task acceptance.

Final acceptance remains the responsibility of the human maintainer.
