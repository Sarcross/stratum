# Stratum Codex skill catalogue

Open Stratum in Codex and type the skill name followed by the task and relevant references. For example, `$stratum-plan investigate issue #<number>` requests investigation only. The links below open the repository-local instructions.

| Invocation and context | Expected result |
|---|---|
| [`$stratum-plan orient me`](../../.agents/skills/stratum-plan/SKILL.md) | Read-only repository summary and next action |
| [`$stratum-plan investigate <task or issue>`](../../.agents/skills/stratum-plan/SKILL.md) | Findings, options, risks and contract needs |
| [`$stratum-plan propose a contract for <component and task>`](../../.agents/skills/stratum-plan/SKILL.md) | Proposed component contract |
| [`$stratum-plan prepare a plan for <task or issue>`](../../.agents/skills/stratum-plan/SKILL.md) with applicable contract and milestone | Proposed implementation plan |
| [`$stratum-implement <plan and approval reference>`](../../.agents/skills/stratum-implement/SKILL.md) | Scoped implementation, tests, evidence and review handoff |
| [`$stratum-resume <approved plan>`](../../.agents/skills/stratum-resume/SKILL.md) | Remaining work reconciled with the current repository |
| [`$stratum-review <plan, task and diff baseline>`](../../.agents/skills/stratum-review/SKILL.md) in a separate session | Independent findings and validation assessment |
| [`$stratum-review audit documentation for <scope>`](../../.agents/skills/stratum-review/SKILL.md) | Consistency findings and recommended corrections |
| [`$stratum-remediate <plan and accepted findings>`](../../.agents/skills/stratum-remediate/SKILL.md) | Verified fixes, regression checks and remaining risks |
| [`$stratum-commit-message <change selection>`](../../.agents/skills/stratum-commit-message/SKILL.md) | Suggested commit text |
| [`$stratum-pull-request <plan or task>`](../../.agents/skills/stratum-pull-request/SKILL.md) | Suggested title and complete PR description |
| [`$stratum-package-release`](../../.agents/skills/stratum-package-release/SKILL.md) with optional release revision | Build and verify the local archive and checksum, or print runnable commands if execution is unavailable |

Invocation grants no additional authority. Follow the [agent instructions](../../AGENTS.md) and [development workflow](agentic-development.md). Keep this catalogue aligned with demonstrated workflow needs and link to authoritative procedures instead of copying them.
