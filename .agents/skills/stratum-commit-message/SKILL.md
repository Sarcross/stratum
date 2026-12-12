---
name: stratum-commit-message
description: Draft a Stratum commit message for a specified set of repository changes.
---

Inspect the intended diff, including relevant new files. Respect the requested baseline or staged selection. If competing change sets make intent unclear, clarify the selection first.

Keep the commit draft to a descriptive prefixed subject and brief action bullets following [CONTRIBUTING.md §13](../../../CONTRIBUTING.md). Describe the actual coherent change. Leave staging, committing and all other mutations to the maintainer.

Apply the [next skill guidance](../../../docs/workflows/agentic-development.md#next-skill). If a PR draft is still needed, suggest `$stratum-pull-request` with the task or plan.
