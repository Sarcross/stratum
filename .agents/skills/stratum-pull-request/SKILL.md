---
name: stratum-pull-request
description: Draft a title and complete pull request description for a Stratum task or plan without publishing it.
---

Inspect the actual changes, associated issue or plan, applicable contracts and ADRs, documentation, validation evidence and independent review findings. Distinguish observed results, pending checks and inapplicable items.

Return a suggested title and fill out the [pull request template](../../../.github/pull_request_template.md). Include purpose, approved scope, implementation, security implications, limitations, deferred work and remaining acceptance requirements. Never infer approval from implementation completion. Provide text only. Leave Git and PR operations to the [maintainer](../../../CONTRIBUTING.md).

Apply the [next skill guidance](../../../docs/workflows/agentic-development.md#next-skill). If a commit message is still needed, suggest `$stratum-commit-message` for the intended changes. Otherwise leave publication to the maintainer.
