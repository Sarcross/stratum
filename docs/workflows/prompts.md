# Stratum Agent Prompts

## 1. Purpose

This document contains reusable prompts for recurring agent-assisted development activities. The prompts provide consistent entry points into Stratum's repository context and development workflow. They are intended for use with Codex or equivalent repository-aware development agents.

## 2. Repository Orientation

Use this prompt when establishing a new agent session or when an agent needs to understand the current project state before receiving an implementation task.

```text
Orient yourself within the Stratum repository.

Read the applicable AGENTS.md instructions and identify the authoritative project documentation.

Inspect the current repository state, development roadmap, accepted architectural decisions, component contracts, implementation plans, and relevant existing code.

Keep discovery proportional to understanding the current project state. Do not read unrelated files unnecessarily.

Identify:

1. The purpose and current maturity of Stratum.
2. The principal architectural constraints.
3. The current development milestone.
4. Relevant active implementation plans.
5. Existing implementation and validation infrastructure.
6. Important authorization and execution boundaries.
7. Missing context, inconsistencies, or blockers.

Do not modify repository files.

Do not perform source control modifications, privileged operations, dependency installation, or external writes.

Provide a concise orientation summary and recommend the next appropriate development activity.
```

## 3. Task Investigation

Use this prompt to investigate a proposed feature or defect before preparing a component contract or implementation plan.

```text
Investigate the following Stratum development task:

[TASK DESCRIPTION OR GITHUB ISSUE REFERENCE]

Follow the applicable repository instructions.

Inspect the current implementation, relevant tests, architectural decisions, component contracts, development standards, and security requirements.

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

Do not perform privileged operations, source control modifications, or external writes.

Report your findings and recommend the next planning step.
```

## 4. Component Contract Preparation

Use this prompt when a significant component does not yet have an accepted contract.

```text
Prepare a proposed Stratum component contract for:

[COMPONENT NAME]

Associated task:

[TASK DESCRIPTION OR GITHUB ISSUE REFERENCE]

Follow AGENTS.md and the component contract conventions
under docs/contracts/.
```

## 5. Implementation Planning

Use this prompt when the applicable component requirements have been established or when preparing a plan alongside a proposed component contract.

```text
Prepare an implementation plan for the following Stratum task:

[TASK DESCRIPTION OR GITHUB ISSUE REFERENCE]

Applicable component contract:

[CONTRACT PATH OR IDENTIFIER]

Target milestone or release:

[MILESTONE OR RELEASE]

Follow the applicable AGENTS.md instructions and implementation plan conventions under docs/plans/. Use docs/plans/template.md as the starting point.
```

## 6. Approved Plan Implementation

Use this prompt after the human maintainer has approved the implementation plan.

```text
Implement the approved Stratum implementation plan:

[IMPLEMENTATION PLAN PATH OR IDENTIFIER]

Human approval reference:

[APPROVAL REFERENCE]

Follow all applicable repository instructions, accepted architectural decisions, component contracts, development standards, security requirements, and testing requirements.
```

## 7. Resume an Existing Implementation

Use this prompt when continuing work in a new agent session.

```text
Resume the approved Stratum implementation plan:

[IMPLEMENTATION PLAN PATH OR IDENTIFIER]

Follow the applicable repository instructions. Read the approved plan, current progress, discovery log, validation evidence, and handoff information. Inspect the actual repository state, including existing uncommitted changes and relevant tests. Do not assume that the previous session's handoff remains fully current.
```

## 8. Independent Code Review

Use this prompt in a separate agent session after implementation and development validation.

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

## 9. Review Finding Remediation

Use this prompt after the human maintainer has reviewed the independent findings and identified those to address.

```text
Remediate the accepted independent review findings for:

[IMPLEMENTATION PLAN PATH OR IDENTIFIER]

Accepted findings:

[FINDING REFERENCES OR REVIEW CONTENT]

Follow applicable repository instructions and the existing approved implementation scope. Inspect the actual implementation and relevant tests. Verify that each accepted finding remains applicable before modifying code. Address the identified defects without introducing unrelated refactoring or functionality. Add or refine regression tests where appropriate. Repeat relevant authorized validation. Update affected documentation and the implementation plan's review findings, remediation status, and validation evidence. If a finding requires an architectural change, material scope expansion, new dependency, or changed component interface, request human approval before proceeding. Do not perform privileged operations, dependency installation, source control modifications, or external writes without the required authorization.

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
## 10. Documentation Consistency Review

Use this prompt periodically to identify contradictions between project documentation and actual implementation.

```text
Review Stratum's documentation consistency for:

[COMPONENT OR DOCUMENTATION SCOPE]

Follow applicable repository instructions.

Inspect the relevant architecture documentation, accepted ADRs, component contracts, implementation plans, source code, tests, and public documentation.

Identify:

1. Contradictory requirements.
2. Outdated implementation descriptions.
3. Undocumented supported interfaces.
4. Unsupported claims of implemented functionality.
5. Unsupported compatibility claims.
6. Missing or inaccurate references.
7. Duplicated requirements that have diverged.
8. Material gaps in agent context.

Respect the established authority of each document. Do not silently resolve conflicting accepted requirements. Distinguish editorial corrections from changes requiring architectural or contractual approval. Do not modify files unless documentation changes are explicitly included in the authorized task. Report findings with file references and recommend appropriate corrections.
```

## 11. Pull Request Preparation

Use this prompt to prepare a pull request description without creating or publishing the pull request.

```text
Prepare a pull request description for the Stratum changes associated with:

[IMPLEMENTATION PLAN OR TASK REFERENCE]

Inspect the actual repository changes, applicable implementation plan, validation evidence, independent review findings, and relevant documentation.

Use .github/pull_request_template.md as the starting point.

Accurately summarize:

- Purpose and scope
- Associated issue and implementation plan
- Applicable contracts and ADRs
- Implementation changes
- Security implications
- Validation performed
- Independent review outcome
- Known limitations
- Deferred work
- Remaining acceptance requirements

Provide a suggested pull request title and complete description.

Do not stage, commit, push, create a pull request, merge, or modify external services.
```

## 12. Prompt Maintenance

Prompts should remain aligned with repository governance, development standards, and actual development practices. Avoid duplicating detailed requirements that already exist in authoritative repository documents. Update prompts when recurring development activities reveal missing instructions or preventable errors. New prompts should address demonstrated workflow needs. Do not introduce prompts that weaken authorization boundaries or bypass required human approval.
