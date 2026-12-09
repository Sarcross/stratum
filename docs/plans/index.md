# Stratum Implementation Plans

## 1. Purpose

Implementation plans establish the technical approach, authorized
scope, acceptance criteria, and execution context for significant
Stratum development tasks.

Plans support human-approved autonomous implementation and
continuity between development sessions.

An implementation plan should allow a contributor or development
agent to understand:

- What must be implemented.
- Why the implementation is required.
- Which architectural constraints apply.
- What work has been authorized.
- How the implementation is expected to proceed.
- How correctness will be validated.
- What work has already been completed.
- What remains unresolved.

Implementation plans are version-controlled project artifacts.

## 2. Relationship to Other Project Documents

| Artifact | Responsibility |
|---|---|
| GitHub Issue | Task definition, priority, and discussion |
| Architecture Decision Record | Architectural intent and accepted decisions |
| Component Contract | Required component behaviour and interfaces |
| Implementation Plan | Task-specific approach, scope, progress, and validation |
| Source Code | Actual implementation |
| Tests | Executable verification of behaviour |
| Roadmap | Milestones and release objectives |

Implementation plans must not independently override accepted
architectural decisions or component contracts.

A plan may identify a required architectural or contractual
change, but that change must receive appropriate approval.

GitHub Issues remain the authoritative task backlog.

Implementation plans should not duplicate the complete issue
description or issue discussion when a reference is sufficient.

## 3. When a Plan Is Required

An implementation plan is required for significant work,
including:

- New executable components.
- New provisioning modules.
- Changes to component interfaces.
- Security-sensitive implementation.
- Privilege management changes.
- Release acquisition or packaging changes.
- Substantial refactoring.
- Changes affecting multiple components.
- Introduction of external dependencies.
- Complex defect remediation.
- Significant testing infrastructure.

Minor documentation corrections and straightforward maintenance
may use a concise approved task description instead of a
dedicated plan.

An agent must not use this exception to avoid planning
significant implementation work.

When the appropriate planning scope is unclear, request
clarification from the human maintainer.

## 4. Plan Naming Convention

Implementation plans use a four-digit sequential identifier
followed by a descriptive lowercase kebab-case title.

Examples:

    0001-bootstrapper.md
    0002-framework-initialization.md
    0003-package-management-library.md

The plan identifier uses the following format:

    PLAN-0001

Plan identifiers are independent of GitHub Issue numbers,
milestone identifiers, and release versions.

Identifiers must remain stable after assignment.

Do not reuse identifiers belonging to cancelled, superseded,
or completed plans.

The next available identifier should be determined from the
existing plan register and repository contents.

## 5. Plan Location

Implementation plans reside in:

    docs/plans/

The reusable implementation plan template is:

    docs/plans/template.md

New plans should follow the template while adapting the level
of detail to the complexity of the task.

Sections that are not applicable should be identified explicitly.

Do not invent requirements merely to populate a template.

## 6. Plan Register

| ID | Title | Issue | Milestone | Status |
|---|---|---|---|---|
| - | No implementation plans registered | - | - | - |

Update this register when plans are created or their status
changes.

The template is not an implementation plan and must not be
assigned a plan identifier.

## 7. Plan Status Definitions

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

A plan may contain completed implementation stages while its
overall status remains In Progress or In Review.

Implementation completion is distinct from final acceptance.

## 8. Plan Lifecycle

### 8.1 Investigation

The planning agent or contributor should:

- Inspect repository state.
- Identify the relevant GitHub Issue.
- Review applicable project documentation.
- Inspect existing implementation and tests.
- Identify relevant architectural decisions.
- Identify applicable component contracts.
- Investigate external requirements where necessary.
- Identify dependencies, risks, and assumptions.
- Identify unresolved questions.

Investigation must remain within applicable authorization
and execution boundaries.

Planning does not authorize privileged operations or system
modification.

### 8.2 Proposal

The proposed plan should establish:

- Objective.
- Current implementation context.
- Authorized scope.
- Explicit non-goals.
- Implementation approach.
- Expected affected files.
- Dependency requirements.
- Security implications.
- Acceptance criteria.
- Validation strategy.
- Recovery considerations.
- Outstanding decisions.

Acceptance criteria must be observable and sufficiently
specific to support meaningful validation.

A proposed plan must distinguish confirmed requirements from
assumptions and recommendations.

### 8.3 Approval

The human maintainer reviews and approves the proposed plan.

Approval establishes the scope within which implementation
may proceed autonomously.

Agents must not approve their own implementation plans.

The approval record should identify the approved scope and
the source of human authorization.

Approval of a plan does not implicitly authorize:

- Privileged execution.
- Actual system provisioning.
- External write operations.
- Introduction of unapproved dependencies.
- Source control modifications reserved for the maintainer.
- Architectural changes not explicitly approved.

### 8.4 Implementation

After approval, the implementing agent may:

- Modify files within the approved scope.
- Implement the proposed functionality.
- Develop relevant tests.
- Execute permitted validation.
- Resolve implementation defects.
- Update affected documentation.
- Record material discoveries.
- Maintain implementation progress.

The implementation plan should remain current enough to
support continuation by another agent.

### 8.5 Review

Completed implementation enters independent review.

The review agent should inspect the actual implementation,
approved plan, applicable contracts, and validation evidence.

Review findings and their disposition should be recorded
in the plan or referenced through an appropriate review artifact.

Review requirements are defined in
[Contributing](../../CONTRIBUTING.md).

### 8.6 Acceptance

Final acceptance requires human approval and satisfaction of
the applicable definition-of-done requirements.

The implementation plan should record:

- Completed implementation.
- Observed validation results.
- Independent review outcome.
- Resolved blocking findings.
- Known limitations.
- Approved deferred work.
- Final acceptance status.

An agent must not independently mark a plan Accepted.

## 9. Plan Structure

Implementation plans should contain the following sections:

1. Metadata and status.
2. Objective.
3. References.
4. Current context.
5. Scope.
6. Non-goals.
7. Requirements.
8. Assumptions and open questions.
9. Implementation approach.
10. Expected file changes.
11. Dependencies.
12. Security and operational considerations.
13. Failure handling and recovery.
14. Acceptance criteria.
15. Validation strategy.
16. Implementation stages and progress.
17. Decision and discovery log.
18. Validation evidence.
19. Independent review.
20. Handoff and remaining work.
21. Approval and acceptance record.

The template provides a consistent starting point.

Plans should contain enough detail to support implementation
without becoming unnecessarily prescriptive.

## 10. Scope Management

An approved plan establishes the boundaries of autonomous
implementation.

### 10.1 Permitted Implementation Refinement

The implementing agent may make ordinary implementation
decisions within the approved scope.

Examples include:

- Selecting appropriate function boundaries.
- Improving internal naming.
- Correcting implementation defects.
- Adding relevant test cases.
- Refining error messages.
- Updating affected documentation.
- Adjusting internal logic without changing approved behaviour.

Material implementation decisions should be recorded when
they affect future maintainability or validation.

### 10.2 Changes Requiring Approval

Renewed human approval is required when implementation
would materially alter:

- Approved functionality.
- Component responsibilities.
- Public interfaces.
- Architectural constraints.
- Security boundaries.
- External dependencies.
- Supported platforms.
- Acceptance criteria.
- Authorized execution environments.
- Significant expected deliverables.

Do not silently expand scope to resolve an unexpected
implementation difficulty.

Pause the affected work and document the proposed change.

Unrelated approved work may continue where doing so does
not depend on the unresolved decision.

## 11. Living Plan Requirements

Implementation plans are living documents during active work.

The following sections should be maintained as implementation
progresses:

- Implementation stages and progress.
- Decision and discovery log.
- Validation evidence.
- Review findings.
- Known limitations.
- Handoff and remaining work.

Updates should reflect observed events rather than speculative
or anticipated outcomes.

Do not mark an implementation stage complete merely because
its intended code has been written.

Record outstanding validation where applicable.

### 11.1 Approved Baseline

The approved objective, scope, non-goals, and acceptance
criteria establish the implementation baseline.

Do not silently rewrite the approved baseline to match
an incomplete or divergent implementation.

Material changes must be recorded and approved.

### 11.2 Progress Records

Progress records should identify:

- Completed work.
- Current implementation state.
- Outstanding work.
- Relevant blockers.
- Validation performed.
- Significant discoveries.

Use concise summaries rather than a chronological transcript
of every editing operation.

### 11.3 Decision and Discovery Log

Record discoveries that materially affect implementation.

Examples include:

- Unexpected platform behaviour.
- External utility limitations.
- Previously undocumented dependencies.
- Security-sensitive implementation constraints.
- Changes to the proposed implementation approach.
- Reasons for rejecting a significant alternative.

Do not use the decision log to introduce unauthorized
architectural decisions.

## 12. Session Continuity

A plan should provide sufficient durable context for another
agent to resume implementation.

Before ending an incomplete implementation session, record:

- Current implementation stage.
- Files materially affected.
- Work completed.
- Remaining work.
- Last observed validation results.
- Known defects.
- Unresolved decisions.
- Relevant environmental limitations.
- Recommended next action.

A subsequent agent must inspect the actual repository state
rather than assume the handoff remains current.

Do not assume that an implementation plan accurately reflects
uncommitted changes made outside the previous session.

## 13. Validation Evidence

Validation evidence must identify actual execution outcomes.

Record where relevant:

- Command or procedure.
- Execution environment.
- Relevant tool version.
- Observed result.
- Failure details.
- Skipped checks.
- Remaining validation requirements.

Use the result classifications defined in
[Testing](../testing.md).

Do not represent planned validation as executed validation.

Avoid copying unnecessarily large command output into
implementation plans.

Summarize meaningful evidence and reference retained output
where appropriate.

Never include credentials or sensitive information.

## 14. Review Findings

Review findings should remain traceable to the implementation
and approved requirements.

Record or reference:

- Finding identifier.
- Severity.
- Affected component or file.
- Description.
- Disposition.
- Remediation status.
- Relevant validation.

Unresolved blocking findings prevent final acceptance.

Deferral of findings requires human approval where applicable.

## 15. Completed Plans

Accepted implementation plans should remain in the repository
as historical development context.

Do not remove completed plans merely because their associated
functionality has been implemented.

Subsequent changes should use new plans where appropriate.

A completed plan describes the implementation task undertaken
at that time.

Current component behaviour is governed by applicable
contracts and current implementation rather than historical
plans alone.

## 16. Superseded and Cancelled Plans

Plans that are superseded or cancelled should remain available
where they provide useful historical context.

Record:

- The reason for the status change.
- The replacement plan, where applicable.
- Any remaining implementation implications.
- Human authorization for the change.

Do not reuse historical plan identifiers.

## 17. Plan Maintenance Responsibilities

The planning agent is responsible for preparing a coherent
implementation proposal.

The implementing agent is responsible for maintaining progress,
discoveries, validation evidence, and handoff context.

The independent review agent is responsible for reporting
review findings.

The human maintainer is responsible for approval, material
scope changes, and final acceptance.

Source control operations remain human-managed.

## 18. Related Documentation

- [Implementation Plan Template](template.md)
- [Component Contracts](../contracts/index.md)
- [Development Roadmap](../roadmap.md)
- [Architecture Decision Records](../adr/index.md)
- [Development Standards](../development-standards.md)
- [Security](../security.md)
- [Testing](../testing.md)
- [Contribution Guidelines](../../CONTRIBUTING.md)
- [Agent Instructions](../../AGENTS.md)
