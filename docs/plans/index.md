# Stratum Implementation Plans

## 1. Purpose

Implementation plans establish the technical approach, authorized scope, acceptance criteria, and execution context for significant Stratum development tasks. Implementation plans are version-controlled project artifacts. An implementation plan should allow a contributor or development agent to understand:

- What must be implemented.
- Why the implementation is required.
- Which architectural constraints apply.
- How the implementation is expected to proceed.

## 2. Relationship to Other Project Documents

| Artifact | Responsibility |
|---|---|
| GitHub Issue | Task definition, priority, and discussion |
| Architecture Decision Record | Architectural intent and accepted decisions |
| Component Contract | Required component behaviour and interfaces |
| Implementation Plan | Task-specific approach, scope, progress, and validation |
| Roadmap | Milestones and release objectives |

Implementation plans must not independently override accepted architectural decisions or component contracts. A plan may identify a required architectural or contractual change, but that change must receive appropriate approval. GitHub Issues remain the authoritative task backlog. Implementation plans should not duplicate the complete issue description or issue discussion when a reference is sufficient.

## 3. Plan Naming Convention

Implementation plans use a four-digit sequential identifier followed by a descriptive lowercase kebab-case title.

Examples:

    0001-bootstrapper.md
    0002-framework-initialization.md
    0003-package-management-library.md

The plan identifier uses the following format:

    PLAN-0001

## 4. Plan Location

Implementation plans reside in:

    docs/plans/

The reusable implementation plan template is:

    docs/plans/template.md

New plans should follow the template while adapting the level of detail to the complexity of the task.

## 5. Plan Register

| ID | Title | Issue | Milestone | Status |
|---|---|---|---|---|
| [PLAN-0001](0001-repository-local-codex-skills.md) | Migrate reusable prompts to repository-local Codex skills | — | — | Accepted |
| [PLAN-0002](0002-bootstrapper.md) | Standalone POSIX-compatible bootstrapper | [#3](https://github.com/Sarcross/stratum/issues/3) | M2 | Accepted |
| [PLAN-0003](0003-bootstrapper-refactoring.md) | Refactor the standalone bootstrapper | — | M2 | Accepted |
| [PLAN-0004](0004-shared-ui-library.md) | Shared user interface library | [#6](https://github.com/Sarcross/stratum/issues/6) | M3 | Accepted |
| [PLAN-0005](0005-provisioning-orchestrator.md) | Minimal provisioning orchestrator | [#9](https://github.com/Sarcross/stratum/issues/9) | M4 | Accepted |
| [PLAN-0006](0006-simplified-bootstrap-and-setup.md) | Simplify bootstrap and setup | — | M2, M4 | In Review |

Update this register when plans are created or their status changes.

## 6. Plan Status Definitions

| Status | Meaning |
|---|---|
| Draft | Initial investigation or incomplete proposal |
| Proposed | Ready for human review and approval |
| Approved | Human maintainer has authorized the implementation scope |
| In Progress | Approved implementation is underway |
| Blocked | Progress depends on an unresolved requirement or prerequisite |
| In Review | Implementation is ready for independent review or acceptance |
| Accepted | Applicable requirements have been satisfied and accepted |
| Deferred | Implementation is intentionally postponed |
| Cancelled | Implementation is no longer intended |
| Superseded | Replaced by another implementation plan |

## 7. Living Plan Requirements

Implementation plans are living documents during active work.

The following sections should be maintained as implementation progresses:

- Implementation stages and progress
- Decision and discovery log
- Review findings
- Handoff and remaining work

### 7.1 Approved Baseline

The approved objective, scope, non-goals, and acceptance criteria establish the implementation baseline. Material changes must be recorded and approved.

### 7.2 Progress Records

Progress records should identify:

- Completed work
- Current implementation state
- Outstanding work
- Relevant blockers
- Validation performed
- Significant discoveries

Use concise summaries rather than a chronological transcript of every editing operation.

### 7.3 Decision and Discovery Log

Record discoveries that materially affect implementation.

Examples include:

- Unexpected platform behaviour
- External utility limitations
- Previously undocumented dependencies
- Security-sensitive implementation constraints
- Changes to the proposed implementation approach
- Reasons for rejecting a significant alternative

## 8. Session Continuity

A plan should provide sufficient durable context for another
agent to resume implementation.

Before ending an incomplete implementation session, record:

- Current implementation stage
- Files materially affected
- Work completed
- Remaining work
- Last observed validation results
- Known defects
- Unresolved decisions
- Recommended next action

## 9. Completed Plans

Accepted implementation plans should remain in the repository as historical development context. Do not remove completed plans merely because their associated functionality has been implemented. Subsequent changes should use new plans where appropriate. A completed plan describes the implementation task undertaken at that time. Current component behaviour is governed by applicable contracts and current implementation rather than historical plans alone.

## 10. Related Documentation

- [Implementation Plan Template](template.md)
- [Component Contracts](../contracts/index.md)
- [Development Roadmap](../roadmap.md)
- [Architecture Decision Records](../adr/index.md)
- [Development Standards](../development-standards.md)
- [Security](../security.md)
- [Testing](../testing.md)
- [Contribution Guidelines](../../CONTRIBUTING.md)
- [Agent Instructions](../../AGENTS.md)
