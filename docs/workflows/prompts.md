# Stratum Agent Prompts

## 1. Purpose

This document contains reusable prompts for recurring
agent-assisted development activities.

The prompts provide consistent entry points into Stratum's
repository context and development workflow.

They are intended for use with Codex or equivalent
repository-aware development agents.

## 2. Usage

Select the prompt appropriate to the current development
activity.

Replace bracketed placeholders with actual task references
and repository paths.

Provide only the additional context required for the task.

Agents should discover applicable repository instructions,
architecture, contracts, plans, and implementation rather
than depend on duplicated project descriptions.

These prompts do not independently authorize privileged
execution, external writes, source control operations,
or architectural changes.

The governing instructions remain:

- [AGENTS.md](../../AGENTS.md)
- [Contribution Guidelines](../../CONTRIBUTING.md)
- [Agentic Development Workflow](agentic-development.md)
- [Security](../security.md)
- [Testing](../testing.md)

## 3. Repository Orientation

Use this prompt when establishing a new agent session or
when an agent needs to understand the current project state
before receiving an implementation task.

```text
Orient yourself within the Stratum repository.

Read the applicable AGENTS.md instructions and identify
the authoritative project documentation.

Inspect the current repository state, development roadmap,
accepted architectural decisions, component contracts,
implementation plans, and relevant existing code.

Keep discovery proportional to understanding the current
project state. Do not read unrelated files unnecessarily.

Identify:

1. The purpose and current maturity of Stratum.
2. The principal architectural constraints.
3. The current development milestone.
4. Relevant active implementation plans.
5. Existing implementation and validation infrastructure.
6. Important authorization and execution boundaries.
7. Missing context, inconsistencies, or blockers.

Do not modify repository files.

Do not perform source control modifications, privileged
operations, dependency installation, or external writes.

Provide a concise orientation summary and recommend the
next appropriate development activity.
```

## 4. Task Investigation

Use this prompt to investigate a proposed feature or defect
before preparing a component contract or implementation plan.

```text
Investigate the following Stratum development task:

[TASK DESCRIPTION OR GITHUB ISSUE REFERENCE]

Follow the applicable repository instructions.

Inspect the current implementation, relevant tests,
architectural decisions, component contracts, development
standards, and security requirements.

Determine:

1. The actual problem or requested outcome.
2. Relevant existing functionality.
3. Applicable architectural and contractual requirements.
4. Affected components.
5. Potential implementation approaches.
6. Dependencies and compatibility considerations.
7. Security and operational implications.
8. Required validation.
9. Assumptions and unresolved questions.
10. Whether a new or revised component contract is needed.

Distinguish observed facts from assumptions.

Do not begin executable implementation.

Do not perform privileged operations, source control
modifications, or external writes.

Report your findings and recommend the next planning step.
```

## 5. Component Contract Preparation

Use this prompt when a significant component does not yet
have an accepted contract.

```text
Prepare a proposed Stratum component contract for:

[COMPONENT NAME]

Associated task:

[TASK DESCRIPTION OR GITHUB ISSUE REFERENCE]

Follow AGENTS.md and the component contract conventions
under docs/contracts/.

Review the applicable architectural decisions, architecture
documentation, development standards, security requirements,
testing requirements, and related components.

Use docs/contracts/template.md as the starting point.

Define the component's observable requirements, responsibilities,
non-responsibilities, interfaces, dependencies, execution
context, failure behaviour, resource ownership, security
invariants, safe re-execution requirements, and verification
expectations.

Keep the contract proportional to component complexity.

Use stable requirement identifiers where traceability is useful.

Distinguish established architectural requirements from
proposed component-level decisions.

Identify unresolved questions and assumptions explicitly.

Create or update the proposed contract and its register
entry within docs/contracts/.

Leave the contract in Draft or Proposed status.

Do not mark the contract Accepted without human authorization.

Do not begin executable implementation.

Do not perform privileged operations, source control
modifications, or external writes.

Summarize the proposed contract, material decisions,
open questions, and requirements requiring human approval.
```

## 6. Implementation Planning

Use this prompt when the applicable component requirements
have been established or when preparing a plan alongside
a proposed component contract.

```text
Prepare an implementation plan for the following Stratum task:

[TASK DESCRIPTION OR GITHUB ISSUE REFERENCE]

Applicable component contract:

[CONTRACT PATH OR IDENTIFIER]

Target milestone or release:

[MILESTONE OR RELEASE]

Follow the applicable AGENTS.md instructions and implementation
plan conventions under docs/plans/.

Inspect the actual repository state, relevant implementation,
tests, architectural decisions, component contracts,
development standards, security requirements, and testing
requirements.

Use docs/plans/template.md as the starting point.

Establish:

1. Objective and current context.
2. Implementation scope and explicit non-goals.
3. Applicable requirements and constraints.
4. Assumptions and unresolved questions.
5. Proposed technical approach.
6. Expected affected files.
7. Internal and external dependencies.
8. Security and operational considerations.
9. Failure handling and recovery.
10. Observable acceptance criteria.
11. Validation strategy.
12. Independently understandable implementation stages.

Evaluate significant alternatives where appropriate.

Keep the plan proportional to the task.

Do not introduce unrelated functionality or speculative
architectural complexity.

Create or update the proposed implementation plan and
its register entry.

Leave the plan in Draft or Proposed status.

Do not mark the plan Approved.

Do not begin executable implementation.

Do not perform privileged operations, dependency installation,
source control modifications, or external writes.

Summarize the proposed approach, material trade-offs,
risks, assumptions, and decisions requiring human approval.

Wait for approval before implementation.
```

## 7. Approved Plan Implementation

Use this prompt after the human maintainer has approved
the implementation plan.

```text
Implement the approved Stratum implementation plan:

[IMPLEMENTATION PLAN PATH OR IDENTIFIER]

Human approval reference:

[APPROVAL REFERENCE]

Follow all applicable repository instructions, accepted
architectural decisions, component contracts, development
standards, security requirements, and testing requirements.

Inspect the current repository state before modifying files.

Confirm that the approved scope and required prerequisites
are sufficiently established.

Proceed autonomously within the approved implementation scope.

Develop implementation and tests together.

Use existing framework functionality where appropriate.

Execute applicable authorized non-destructive validation.

Correct implementation defects within the approved scope.

Update affected documentation and maintain the implementation
plan's progress, discovery log, validation evidence, and
handoff information.

Preserve existing user modifications.

Do not expand scope, change accepted architectural decisions,
introduce unapproved dependencies, or materially change
component interfaces without human approval.

Do not execute sudo, actual provisioning, dependency
installation, or destructive system operations unless
separately authorized.

Do not create or switch branches, stage files, commit,
push, merge, or perform external writes.

If a material blocker or requirement ambiguity is encountered,
report it and request clarification.

Continue unrelated approved work where safe.

At completion, report:

1. Implemented functionality.
2. Files created or modified.
3. Significant implementation decisions.
4. Tests and validation actually executed.
5. Observed validation results.
6. Known limitations and unresolved issues.
7. Remaining integration testing.
8. Independent review readiness.

Do not mark the implementation plan Accepted.

Do not represent implementation completion as final acceptance.
```

## 8. Resume an Existing Implementation

Use this prompt when continuing work in a new agent session.

```text
Resume the approved Stratum implementation plan:

[IMPLEMENTATION PLAN PATH OR IDENTIFIER]

Follow the applicable repository instructions.

Read the approved plan, current progress, discovery log,
validation evidence, and handoff information.

Inspect the actual repository state, including existing
uncommitted changes and relevant tests.

Do not assume that the previous session's handoff remains
fully current.

Determine:

1. Which approved implementation stages are complete.
2. Which stages remain outstanding.
3. Whether existing changes match the recorded progress.
4. Which validation results remain applicable.
5. Whether any unresolved blockers or approval requirements
   prevent further implementation.

Continue autonomously within the existing approved scope.

Do not request redundant plan approval unless a material
change is required.

Preserve existing user modifications.

Develop remaining implementation and tests together.

Execute authorized validation and update the living
implementation record.

Do not perform privileged operations, dependency installation,
source control modifications, or external writes without
the required authorization.

Report the resulting implementation state, observed
validation outcomes, and remaining review or acceptance work.
```

## 9. Independent Code Review

Use this prompt in a separate agent session after
implementation and development validation.

```text
Perform an independent review of the Stratum implementation
associated with:

[IMPLEMENTATION PLAN PATH OR IDENTIFIER]

Associated task:

[TASK DESCRIPTION OR GITHUB ISSUE REFERENCE]

Review scope or baseline:

[BRANCH, COMMIT, OR DIFF DESCRIPTION]

Act as an independent reviewer rather than an implementation
agent.

Follow applicable repository instructions.

Inspect the approved implementation plan, component contracts,
architectural decisions, development standards, security
requirements, testing requirements, and actual implementation
changes.

Inspect relevant untracked files when they are part of the
implementation under review.

Do not rely exclusively on the implementation agent's summary.

Evaluate:

1. Functional correctness.
2. Compliance with approved scope.
3. Architectural and contractual compliance.
4. Privilege and security boundaries.
5. External command execution.
6. Failure handling and exit-status propagation.
7. Resource ownership and cleanup.
8. Safe re-execution.
9. Compatibility requirements.
10. Test quality and missing coverage.
11. Documentation accuracy.
12. Observed validation evidence.

Prioritize material defects over stylistic preferences.

Use the P0-P3 severity classifications established in
CONTRIBUTING.md.

For each actionable finding, provide:

- Severity.
- File and line reference where applicable.
- Expected behaviour.
- Observed implementation behaviour.
- Supporting evidence.
- Potential consequences.
- Recommended remediation.

Distinguish confirmed defects from concerns requiring
additional investigation.

Do not manufacture findings.

You may execute applicable non-destructive validation
using already available tools.

Do not modify implementation files.

Do not perform privileged operations, dependency installation,
source control modifications, or external writes.

Conclude with:

- Blocking findings.
- Non-blocking findings.
- Validation performed.
- Validation limitations.
- Residual risks.
- Recommended next action.

Do not grant final implementation acceptance.
```

## 10. Review Finding Remediation

Use this prompt after the human maintainer has reviewed
the independent findings and identified those to address.

```text
Remediate the accepted independent review findings for:

[IMPLEMENTATION PLAN PATH OR IDENTIFIER]

Accepted findings:

[FINDING REFERENCES OR REVIEW CONTENT]

Follow applicable repository instructions and the existing
approved implementation scope.

Inspect the actual implementation and relevant tests.

Verify that each accepted finding remains applicable before
modifying code.

Address the identified defects without introducing unrelated
refactoring or functionality.

Add or refine regression tests where appropriate.

Repeat relevant authorized validation.

Update affected documentation and the implementation plan's
review findings, remediation status, and validation evidence.

If a finding requires an architectural change, material
scope expansion, new dependency, or changed component
interface, request human approval before proceeding.

Do not perform privileged operations, dependency installation,
source control modifications, or external writes without
the required authorization.

Report:

1. Findings addressed.
2. Changes made.
3. Regression tests added or modified.
4. Validation actually executed.
5. Observed results.
6. Findings that could not be resolved.
7. Remaining risks.
8. Follow-up review requirements.

Do not mark the implementation plan Accepted.
```

## 11. Follow-Up Review

Use this prompt to verify remediation of previously
identified findings.

```text
Perform an independent follow-up review of:

[IMPLEMENTATION PLAN PATH OR IDENTIFIER]

Previous findings:

[REVIEW REFERENCES OR FINDING CONTENT]

Inspect the current implementation diff and remediation
changes.

Verify whether the previously identified defects have
been resolved.

Evaluate the associated regression tests and observed
validation evidence.

Check whether remediation introduced new material defects
or changed approved behaviour.

For each previous finding, report:

- Resolved.
- Partially resolved.
- Unresolved.
- No longer applicable.

Provide supporting evidence for the disposition.

Report any newly identified actionable findings using
the established severity classifications.

Do not modify implementation files.

Do not perform privileged operations, dependency installation,
source control modifications, or external writes.

Identify remaining blockers and recommend the next
appropriate action.

Do not grant final human acceptance.
```

## 12. Integration Test Preparation

Use this prompt to prepare actual system validation
without authorizing its execution.

```text
Prepare an integration test procedure for:

[IMPLEMENTATION PLAN PATH OR IDENTIFIER]

Intended test environment:

[DISPOSABLE TEST ENVIRONMENT DESCRIPTION]

Review the approved implementation plan, applicable
component contracts, security requirements, testing
requirements, implementation, and existing validation
evidence.

Identify the behaviours requiring actual system validation.

Prepare a procedure that establishes:

1. Required target environment.
2. Required baseline or snapshot.
3. Stratum revision or release artifact to test.
4. Required prerequisites.
5. Expected system modifications.
6. Required authorization.
7. Exact test commands or manual procedures.
8. Expected observable outcomes.
9. Relevant failure scenarios.
10. Safe re-execution scenarios.
11. Cleanup and recovery procedures.
12. Evidence to capture.

Distinguish development validation from actual integration
testing.

Do not assume that WSL is an authorized provisioning target.

Do not execute actual provisioning, sudo commands, package
installation, or system modification.

Do not perform source control modifications or external
writes.

Provide the test procedure for human review and execution.
```

## 13. Integration Test Result Analysis

Use this prompt after the human maintainer has executed
the integration test procedure and captured the results.

```text
Analyze the observed integration test results for:

[IMPLEMENTATION PLAN PATH OR IDENTIFIER]

Test environment:

[ENVIRONMENT DESCRIPTION]

Executed procedure:

[TEST PROCEDURE REFERENCE]

Observed results:

[COMMAND OUTPUT, LOGS, OR TEST OBSERVATIONS]

Compare the observed results with the approved acceptance
criteria and component requirements.

Identify:

1. Satisfied acceptance criteria.
2. Unsatisfied acceptance criteria.
3. Inconclusive results.
4. Unexpected behaviour.
5. Potential implementation defects.
6. Environmental limitations.
7. Required additional evidence.
8. Recommended remediation or follow-up validation.

Do not assume that missing evidence establishes successful
execution.

Distinguish confirmed defects from hypotheses.

Update the implementation plan's validation evidence when
authorized and supported by the supplied results.

Do not perform actual provisioning, privileged operations,
source control modifications, or external writes.

Do not mark the implementation plan Accepted.

Recommend the next appropriate action.
```

## 14. Documentation Consistency Review

Use this prompt periodically to identify contradictions
between project documentation and actual implementation.

```text
Review Stratum's documentation consistency for:

[COMPONENT OR DOCUMENTATION SCOPE]

Follow applicable repository instructions.

Inspect the relevant architecture documentation, accepted
ADRs, component contracts, implementation plans, source
code, tests, and public documentation.

Identify:

1. Contradictory requirements.
2. Outdated implementation descriptions.
3. Undocumented supported interfaces.
4. Unsupported claims of implemented functionality.
5. Unsupported compatibility claims.
6. Missing or inaccurate references.
7. Duplicated requirements that have diverged.
8. Material gaps in agent context.

Respect the established authority of each document.

Do not silently resolve conflicting accepted requirements.

Distinguish editorial corrections from changes requiring
architectural or contractual approval.

Do not modify files unless documentation changes are
explicitly included in the authorized task.

Report findings with file references and recommend
appropriate corrections.
```

## 15. Implementation Handoff

Use this prompt when ending a development session before
the implementation has been fully accepted.

```text
Prepare a durable implementation handoff for:

[IMPLEMENTATION PLAN PATH OR IDENTIFIER]

Inspect the actual repository state and relevant
implementation changes.

Update the living implementation plan with:

- Current implementation stage.
- Completed work.
- Outstanding work.
- Materially affected files.
- Significant implementation decisions.
- Observed validation results.
- Known defects.
- Unresolved requirements.
- Current blockers.
- Remaining review and integration testing.
- Recommended next action.

Ensure that another agent can resume the task without
access to this conversation.

Do not claim that unexecuted validation passed.

Do not mark the implementation plan Accepted.

Do not perform source control modifications or external
writes.

Provide a concise handoff summary for the human maintainer.
```

## 16. Pull Request Preparation

Use this prompt to prepare a pull request description
without creating or publishing the pull request.

```text
Prepare a pull request description for the Stratum changes
associated with:

[IMPLEMENTATION PLAN OR TASK REFERENCE]

Inspect the actual repository changes, applicable
implementation plan, validation evidence, independent
review findings, and relevant documentation.

Use .github/pull_request_template.md as the starting point.

Accurately summarize:

- Purpose and scope.
- Associated issue and implementation plan.
- Applicable contracts and ADRs.
- Implementation changes.
- Security implications.
- Validation performed.
- Independent review outcome.
- Known limitations.
- Deferred work.
- Remaining acceptance requirements.

Mark checklist items complete only where supported by
observed evidence or recorded human authorization.

Identify non-applicable requirements explicitly.

Provide a suggested pull request title and complete
description.

Do not stage, commit, push, create a pull request, merge,
or modify external services.
```

## 17. Release Readiness Review

Use this prompt when preparing an authorized release
readiness assessment.

```text
Assess Stratum's readiness for the proposed release:

[RELEASE VERSION]

Review the release objectives in docs/roadmap.md, current
repository state, relevant implementation plans, component
contracts, validation evidence, independent review findings,
release packaging requirements, and public documentation.

Determine whether:

1. Required release scope is implemented.
2. Applicable acceptance criteria are satisfied.
3. Required validation has been completed.
4. Blocking findings have been resolved.
5. Known limitations are documented.
6. Version metadata is consistent.
7. Release packaging requirements are satisfied.
8. The release artifact can be validated.
9. Installation instructions reflect actual behaviour.
10. Required human acceptance has been recorded.

Identify missing evidence and unresolved release blockers.

Do not publish release artifacts, create tags, modify
remote repositories, or execute actual provisioning.

Provide a release readiness report and recommend the
remaining actions required before human-authorized
publication.
```

## 18. Prompt Maintenance

Prompts should remain aligned with repository governance,
development standards, and actual development practices.

Avoid duplicating detailed requirements that already exist
in authoritative repository documents.

Update prompts when recurring development activities reveal
missing instructions or preventable errors.

New prompts should address demonstrated workflow needs.

Do not introduce prompts that weaken authorization
boundaries or bypass required human approval.
