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

Explain what problem the implementation addresses and why the work is required.

## 3. References

Identify relevant project documents and external references.

## 4. Current Context

Describe the relevant repository and implementation state.

Include:

- Existing functionality
- Relevant components
- Existing tests
- Known limitations
- Current implementation gaps
- Material environmental constraints

## 5. Scope

Define the functionality and changes included in this plan.

- [ ] Authorized deliverable.
- [ ] Authorized deliverable.
- [ ] Authorized deliverable.

Replace these placeholders with task-specific deliverables.

## 6. Requirements

### 6.1 Functional Requirements

| ID | Requirement | Source |
|---|---|---|
| FR-001 | Describe required behaviour | Reference |

### 6.2 Non-Functional Requirements

| ID | Requirement | Source |
|---|---|---|
| NFR-001 | Describe applicable quality or operational requirement | Reference |

### 6.3 Architectural Constraints

Identify architectural decisions that directly constrain
the implementation.

### 6.4 Compatibility Requirements

Identify relevant shell, platform, dependency, and interface
compatibility requirements.

Do not introduce unsupported compatibility claims.

## 7. Assumptions and Open Questions

### 7.1 Assumptions

| ID | Assumption | Impact if Incorrect | Status |
|---|---|---|---|
| AS-001 | Describe assumption | Describe impact | Unconfirmed |

### 7.2 Open Questions

| ID | Question | Impact | Resolution |
|---|---|---|---|
| OQ-001 | Describe unresolved question | Describe impact | Pending |

Identify which questions prevent approval or implementation. Do not treat unresolved assumptions as established requirements.

## 8. Implementation Approach

Describe the proposed technical approach.

Include where applicable:

- Component responsibilities
- Execution sequence
- Function boundaries
- Data flow
- Configuration handling
- External command execution
- Error propagation
- Resource ownership
- Cleanup responsibilities
- Interaction with existing components

Use diagrams or pseudocode where they improve clarity.

## 9. Dependencies

### 9.1 Internal Dependencies

| Dependency | Purpose | Availability |
|---|---|---|
| Component or library | Describe purpose | Existing or planned |

### 9.2 External Dependencies

| Dependency | Purpose | Source | Approval |
|---|---|---|---|
| Dependency | Describe purpose | Approved source | Pending or approved |

### 9.3 Implementation Prerequisites

Identify work, contracts, decisions, or environmental conditions required before implementation can proceed.

## 10. Security and Operational Considerations

Identify applicable security requirements.

Consider:

- Privilege boundaries
- External input validation
- Filesystem operations
- Network operations
- Artifact acquisition
- Credential handling
- Temporary resources
- Existing user configuration
- Safe re-execution
- Background process management

### 10.1 Privileged Operations

| Operation | Reason | Execution Authorization |
|---|---|---|
| Describe operation | Explain necessity | Not authorized or explicitly authorized |

Distinguish implementing privileged code from executing it.

### 10.2 External Operations

Identify external network or service interactions required during implementation or validation.

## 11. Failure Handling and Recovery

Describe expected failure behaviour.

Consider:

- Invalid input
- Missing dependencies
- External command failure
- Partial execution
- User cancellation
- Execution interruption
- Cleanup failure
- Existing system state
- Safe re-execution

## 12. Acceptance Criteria

Acceptance criteria must describe observable outcomes.

| ID | Criterion | Verification Method | Status |
|---|---|---|---|
| AC-001 | Describe observable required outcome | Test or inspection | Pending |
| AC-002 | Describe observable required outcome | Test or inspection | Pending |

Each criterion should be traceable to the approved scope or an applicable requirement.

Use the following status values:

- Pending
- Satisfied
- Unsatisfied
- Blocked
- Not Applicable

## 13. Decision and Discovery Log

Record material implementation discoveries and decisions.

| Date | Discovery or Decision | Rationale | Impact | Approval |
|---|---|---|---|---|
| - | No entries | - | - | - |

Record significant deviations from the proposed approach.

Do not use this section to authorize architectural changes
or material scope expansion.

### Review Findings

When applicable, record each finding, its severity, and its resolution or current status.

## 14. Validation Evidence

Record actual validation outcomes.

| ID | Command or Procedure | Environment | Result | Evidence or Notes |
|---|---|---|---|---|
| VAL-001 | Not yet executed | Not applicable | Not Run | Pending |

Use the result classifications defined in [Testing](../testing.md):

## 15. Handoff and Remaining Work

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

## 16. Definition of Done

- [ ] Approved implementation scope satisfied
- [ ] Applicable architectural decisions respected
- [ ] Development standards followed
- [ ] Relevant tests developed alongside implementation
- [ ] Required automated validation passed
- [ ] Safe re-execution considered and tested where applicable
- [ ] Affected documentation updated
- [ ] Implementation plan updated with observed results
- [ ] Independent review completed
- [ ] Blocking review findings resolved
- [ ] Required integration testing completed
- [ ] Human approval obtained

Identify non-applicable requirements explicitly.

## 17. Approval and Acceptance Record

### 17.1 Implementation Approval

| Field | Value |
|---|---|
| Status | Pending |
| Approved By | Not approved |
| Approval Date | Not approved |
| Approved Scope Reference | Not approved |
| Approval Conditions | None recorded |

Implementation must not begin until the required human approval has been obtained.

### 17.2 Approved Scope Changes

| Date | Change | Rationale | Approval |
|---|---|---|---|
| - | No approved scope changes | - | - |

### 17.3 Final Acceptance

| Field | Value |
|---|---|
| Status | Pending |
| Accepted By | Not accepted |
| Acceptance Date | Not accepted |
| Outstanding Conditions | Not evaluated |

Final acceptance remains the responsibility of the human maintainer.
