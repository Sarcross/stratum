# PLAN-NNNN: Implementation Title

## 1. Metadata

| Field | Value |
|---|---|
| Plan Identifier | PLAN-NNNN |
| Status | Draft |
| GitHub Issue | Not assigned |
| Milestone | Not assigned |
| Target Release | Not assigned |
| Component | Not assigned |
| Created | YYYY-MM-DD |
| Last Updated | YYYY-MM-DD |

## 2. Objective

Describe the intended implementation outcome.

Explain what problem the implementation addresses and why
the work is required.

The objective should describe an observable result rather
than a general intention to improve the project.

## 3. References

Identify relevant project documents and external references.

### Architecture

- Applicable ADRs.
- Relevant architecture documentation.

### Component Contracts

- Applicable component contracts.
- Related interface definitions.

### Task Context

- Associated GitHub Issue.
- Relevant milestone.
- Related implementation plans.

### External References

- Relevant authoritative technical documentation.
- External dependency documentation where applicable.

Do not include unrelated references.

## 4. Current Context

Describe the relevant repository and implementation state.

Include:

- Existing functionality.
- Relevant components.
- Existing tests.
- Known limitations.
- Current implementation gaps.
- Material environmental constraints.

Distinguish observed repository state from assumptions.

## 5. Scope

Define the functionality and changes included in this plan.

- [ ] Authorized deliverable.
- [ ] Authorized deliverable.
- [ ] Authorized deliverable.

Replace these placeholders with task-specific deliverables.

The approved scope establishes the boundaries of autonomous
implementation.

## 6. Non-Goals

Identify functionality explicitly excluded from this task.

Examples may include:

- Unrelated components.
- Deferred functionality.
- Architectural changes.
- Unsupported platform expansion.
- Unapproved external dependencies.
- Unrelated refactoring.

Replace examples with applicable task-specific exclusions.

## 7. Requirements

### 7.1 Functional Requirements

| ID | Requirement | Source |
|---|---|---|
| FR-001 | Describe required behaviour | Reference |

### 7.2 Non-Functional Requirements

| ID | Requirement | Source |
|---|---|---|
| NFR-001 | Describe applicable quality or operational requirement | Reference |

### 7.3 Architectural Constraints

Identify architectural decisions that directly constrain
the implementation.

### 7.4 Compatibility Requirements

Identify relevant shell, platform, dependency, and interface
compatibility requirements.

Do not introduce unsupported compatibility claims.

## 8. Assumptions and Open Questions

### 8.1 Assumptions

| ID | Assumption | Impact if Incorrect | Status |
|---|---|---|---|
| AS-001 | Describe assumption | Describe impact | Unconfirmed |

### 8.2 Open Questions

| ID | Question | Impact | Resolution |
|---|---|---|---|
| OQ-001 | Describe unresolved question | Describe impact | Pending |

Identify which questions prevent approval or implementation.

Do not treat unresolved assumptions as established requirements.

## 9. Implementation Approach

Describe the proposed technical approach.

Include where applicable:

- Component responsibilities.
- Execution sequence.
- Function boundaries.
- Data flow.
- Configuration handling.
- External command execution.
- Error propagation.
- Resource ownership.
- Cleanup responsibilities.
- Interaction with existing components.

Use diagrams or pseudocode where they improve clarity.

Do not unnecessarily prescribe internal implementation details
that can be determined safely during approved implementation.

### 9.1 Alternatives Considered

| Alternative | Benefits | Limitations | Disposition |
|---|---|---|---|
| Describe alternative | Describe benefits | Describe limitations | Proposed or rejected |

Document significant alternatives where they materially
influence the proposed approach.

## 10. Expected File Changes

| Path | Change | Responsibility |
|---|---|---|
| path/to/file | Create or modify | Describe purpose |

Identify anticipated implementation, test, and documentation
changes.

Ordinary file-level refinements may occur within approved scope.

Material expansion of affected components requires approval.

## 11. Dependencies

### 11.1 Internal Dependencies

| Dependency | Purpose | Availability |
|---|---|---|
| Component or library | Describe purpose | Existing or planned |

### 11.2 External Dependencies

| Dependency | Purpose | Source | Approval |
|---|---|---|---|
| Dependency | Describe purpose | Approved source | Pending or approved |

Identify version constraints where relevant.

New external dependencies require human authorization.

### 11.3 Implementation Prerequisites

Identify work, contracts, decisions, or environmental conditions
required before implementation can proceed.

## 12. Security and Operational Considerations

Identify applicable security requirements.

Consider:

- Privilege boundaries.
- External input validation.
- Filesystem operations.
- Network operations.
- Artifact acquisition.
- Credential handling.
- Temporary resources.
- Existing user configuration.
- Safe re-execution.
- Background process management.

### 12.1 Privileged Operations

| Operation | Reason | Execution Authorization |
|---|---|---|
| Describe operation | Explain necessity | Not authorized or explicitly authorized |

Distinguish implementing privileged code from executing it.

### 12.2 External Operations

Identify external network or service interactions required
during implementation or validation.

Identify operations requiring additional authorization.

### 12.3 Target Environments

Identify the intended development and integration testing
environments.

Do not assume that WSL is a disposable provisioning target.

## 13. Failure Handling and Recovery

Describe expected failure behaviour.

Consider:

- Invalid input.
- Missing dependencies.
- External command failure.
- Partial execution.
- User cancellation.
- Execution interruption.
- Cleanup failure.
- Existing system state.
- Safe re-execution.

Identify recovery procedures where applicable.

Do not claim transactional rollback unless it is explicitly
implemented and validated.

## 14. Acceptance Criteria

Acceptance criteria must describe observable outcomes.

| ID | Criterion | Verification Method | Status |
|---|---|---|---|
| AC-001 | Describe observable required outcome | Test or inspection | Pending |
| AC-002 | Describe observable required outcome | Test or inspection | Pending |

Each criterion should be traceable to the approved scope
or an applicable requirement.

Use the following status values:

- Pending.
- Satisfied.
- Unsatisfied.
- Blocked.
- Not Applicable.

A criterion must not be marked Satisfied without appropriate
evidence.

## 15. Validation Strategy

### 15.1 Syntax Validation

Identify applicable shell syntax checks.

### 15.2 Static Analysis

Identify applicable static analysis requirements.

### 15.3 Formatting Validation

Identify applicable formatting checks.

### 15.4 Unit Testing

Identify isolated behaviours requiring automated tests.

### 15.5 Mocked Functional Testing

Identify workflows and failure conditions requiring controlled
test doubles.

### 15.6 Integration Testing

Identify behaviours requiring actual system components.

Specify the intended test environment and required authorization.

### 15.7 Safe Re-Execution Testing

Identify repeated execution scenarios and expected outcomes.

### 15.8 Security Validation

Identify security-sensitive behaviours requiring verification.

### 15.9 Validation Limitations

Identify unavailable tools, environmental limitations, or
deferred validation requirements.

## 16. Implementation Stages and Progress

Implementation stages should be independently understandable
and verifiable where practical.

### Stage 1 - Stage Title

Status: Pending

Objective:

Describe the intended stage outcome.

Tasks:

- [ ] Implementation task.
- [ ] Relevant test development.
- [ ] Applicable validation.
- [ ] Documentation updates where required.

Completion evidence:

Not yet available.

### Stage 2 - Stage Title

Status: Pending

Objective:

Describe the intended stage outcome.

Tasks:

- [ ] Implementation task.
- [ ] Relevant test development.
- [ ] Applicable validation.
- [ ] Documentation updates where required.

Completion evidence:

Not yet available.

Add, remove, or refine stages to match the approved task.

## 17. Decision and Discovery Log

Record material implementation discoveries and decisions.

| Date | Discovery or Decision | Rationale | Impact | Approval |
|---|---|---|---|---|
| - | No entries | - | - | - |

Record significant deviations from the proposed approach.

Do not use this section to authorize architectural changes
or material scope expansion.

## 18. Validation Evidence

Record actual validation outcomes.

| ID | Command or Procedure | Environment | Result | Evidence or Notes |
|---|---|---|---|---|
| VAL-001 | Not yet executed | Not applicable | Not Run | Pending |

Use the result classifications defined in
[Testing](../testing.md):

- Passed.
- Failed.
- Not Run.
- Blocked.
- Not Applicable.

Record relevant tool versions where they affect the result.

Do not mark unexecuted checks as passed.

## 19. Independent Review

### 19.1 Review Status

Pending.

### 19.2 Review Context

| Field | Value |
|---|---|
| Reviewer | Not assigned |
| Review Date | Not performed |
| Reviewed Revision | Not assigned |
| Review Scope | Not assigned |
| Review Outcome | Pending |

Identify the reviewed implementation revision or diff
sufficiently to distinguish it from subsequent changes.

### 19.3 Findings

| ID | Severity | Location | Finding | Disposition |
|---|---|---|---|---|
| - | - | - | No review performed | Pending |

### 19.4 Remediation

Describe remediation of accepted findings and associated
validation.

### 19.5 Outstanding Findings

Identify unresolved findings and any approved deferrals.

Unresolved blocking findings prevent final acceptance.

## 20. Known Limitations and Deferred Work

Document limitations remaining after implementation.

| Limitation or Deferred Item | Impact | Follow-Up Reference |
|---|---|---|
| None recorded | - | - |

Do not represent incomplete required functionality as
acceptable deferred work without human authorization.

## 21. Handoff and Remaining Work

Maintain sufficient context for continuation by another
contributor or agent.

### Current Implementation State

Describe the current observed state.

### Completed Work

- No implementation completed.

### Outstanding Work

- Implementation planning and approval.

### Materially Affected Files

- None.

### Current Blockers

- None recorded.

### Last Validation Outcome

No validation performed.

### Recommended Next Action

Complete the proposed implementation plan and obtain
human approval.

## 22. Definition of Done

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

Identify non-applicable requirements explicitly.

## 23. Approval and Acceptance Record

### 23.1 Implementation Approval

| Field | Value |
|---|---|
| Status | Pending |
| Approved By | Not approved |
| Approval Date | Not approved |
| Approved Scope Reference | Not approved |
| Approval Conditions | None recorded |

Implementation must not begin until the required human
approval has been obtained.

### 23.2 Approved Scope Changes

| Date | Change | Rationale | Approval |
|---|---|---|---|
| - | No approved scope changes | - | - |

### 23.3 Final Acceptance

| Field | Value |
|---|---|
| Status | Pending |
| Accepted By | Not accepted |
| Acceptance Date | Not accepted |
| Outstanding Conditions | Not evaluated |

Final acceptance remains the responsibility of the human
maintainer.
