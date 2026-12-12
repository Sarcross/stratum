---
name: stratum-review
description: Independently review a Stratum implementation or audit documentation consistency for a specified scope.
---

Follow [AGENTS.md](../../../AGENTS.md). Keep review read-only. Use only available tools for permitted non-destructive checks.

## Independent implementation review

Use a separate reviewer session. If you implemented the changes, disclose that and request an independent reviewer. Establish the task or issue, approved plan and review baseline. Inspect the actual diff, relevant untracked files, tests and validation evidence independently of the handoff.

Check correctness, scope, ADRs, contracts, standards, [security](../../../docs/security.md), privilege boundaries, external commands, failures and exit status, resource ownership and cleanup, safe re-execution, compatibility, [test coverage](../../../docs/testing.md) and documentation.

Prioritize material defects. Apply [CONTRIBUTING.md §11](../../../CONTRIBUTING.md) for P0–P3 severity, blocking and deferral. For each finding give severity, file and line where applicable, expected and observed behaviour, evidence, consequences and remediation. Separate confirmed defects from open concerns. Say when none were found.

Conclude with blocking and non-blocking findings, validation performed, limitations, residual risks and next action. Do not grant acceptance.

## Documentation consistency

Compare the requested documents with architecture, ADRs, contracts, plans, implementation, tests and public claims. Flag contradictions, divergent duplication, stale descriptions, undocumented interfaces, unsupported functionality or compatibility claims, bad references and missing agent context. Cite files and recommend corrections, separating editorial fixes from approval-sensitive decisions. Surface conflicting authorities. Leave edits to separately authorized work. This audit alone does not constitute independent implementation review.

Apply the [next skill guidance](../../../docs/workflows/agentic-development.md#next-skill). After a clean independent review, suggest `$stratum-commit-message` only after required validation and human acceptance. For a clean documentation audit, follow the underlying task’s stage.
