# Stratum Agent Instructions

## 1. Project Overview

Stratum is a modular development environment provisioning framework for Debian-based Linux systems. The framework consists of a lightweight standalone bootstrapper, centralized provisioning orchestration, shared libraries, and functional provisioning modules. Stratum is designed to support minimally provisioned systems, interactive component selection, safe re-execution, accelerated package acquisition, and minimal privilege escalation. The project is maintained through an agent-assisted development workflow with human architectural authority and final approval.

## 2. Repository Context

The repository is the authoritative source of project context. Before undertaking a task:

1. Read this file and any applicable nested agent instructions
2. Inspect the current repository state
3. Identify the relevant GitHub Issue and implementation plan, where available
4. Read the documentation relevant to the assigned task
5. Inspect existing implementation and tests
6. Identify ambiguities, conflicts, and missing requirements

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
| `docs/workflows/prompts.md` | Repository-local Codex skill catalogue |

### Resolving Conflicts

Accepted ADRs govern architectural decisions. Component contracts govern component behaviour within those architectural constraints. Approved implementation plans govern the scope and approach of individual development tasks. Existing source code and tests provide evidence of implemented behaviour but do not automatically supersede documented requirements. If authoritative sources conflict, report the inconsistency and request clarification before making a material decision.

## 3. Architectural Constraints

Consult the applicable ADRs before modifying behaviour associated with these decisions.

## 4. Development Workflow

Stratum uses human-approved implementation plans followed by autonomous implementation within the approved scope.

### Planning

Before implementing a new task:

- Identify relevant requirements and architectural constraints
- Inspect existing code and tests
- Identify affected components and files
- Propose an implementation approach
- Identify dependencies, risks, and assumptions
- Define acceptance criteria and validation requirements
- Prepare or update the applicable implementation plan

Wait for human approval before beginning implementation. If an applicable implementation plan has already been approved, do not request redundant approval unless material changes are needed.

### Implementation

After approval:

- Implement the approved scope autonomously
- Develop implementation and tests together
- Follow established repository conventions
- Reuse existing functionality where appropriate
- Correct defects within the approved scope
- Update affected documentation
- Record material discoveries and validation results in the plan

Do not introduce unrelated features or speculative abstractions. If implementation requires a material change to the approved approach, stop the affected work and request clarification.

### Review

Implementation must be followed by independent agent review and human approval. The implementing agent must not represent its own review as independent review.

When acting as an independent reviewer:

- Inspect the approved plan and actual implementation diff
- Verify architectural and security compliance
- Examine relevant tests and validation evidence
- Report actionable findings with file and line references
- Do not modify implementation files unless explicitly authorized

## 5. Authorization Boundaries

The following operations are permitted within an approved task:

- Reading repository files
- Inspecting Git status, history, and diffs
- Editing relevant implementation files
- Creating and modifying relevant tests
- Updating affected documentation
- Running non-destructive local validation
- Running isolated tests using controlled test doubles

Explicit approval is required before:

- Expanding the approved implementation scope
- Introducing new external dependencies
- Changing accepted architectural decisions
- Executing privileged commands
- Installing or removing system packages
- Executing actual provisioning operations
- Modifying host operating system configuration
- Performing external write operations
- Creating or modifying GitHub Issues or pull requests

## 6. Source Control

Source control operations are human-managed. Agents may inspect repository state.

## 7. Implementation Standards

Follow `docs/development-standards.md`.

## 8. Execution Environment

The primary development environment is Windows Subsystem for Linux. The disposable Lubuntu virtual machine is the primary integration testing environment. WSL must not be treated as a disposable provisioning target. Do not execute actual provisioning against the development environment.

Follow the requirements in `docs/security.md`.

## 9. Testing and Validation

Develop tests alongside implementation.

Follow `docs/testing.md` and the applicable implementation plan.

## 10. Documentation Maintenance

Update documentation affected by the approved implementation. Maintain consistency between implementation, contracts, plans, and public documentation.
