---
name: stratum-remediate
description: Resolve human-accepted independent review findings within an approved Stratum implementation plan.
---

Identify the approved plan and the maintainer’s accepted findings. Clarify missing acceptance before edits. Recheck each against current changes and tests. Report obsolete or disputed findings without applying speculative fixes.

Fix only applicable accepted defects. Follow [AGENTS.md](../../../AGENTS.md) and pause affected work for approval before changing interfaces, architecture, dependencies or material scope. Add or refine regression tests where appropriate and repeat relevant authorized [validation](../../../docs/testing.md).

Update documentation and the [plan](../../../docs/plans/index.md) with findings, disposition and evidence. Report fixes, test changes, checks actually run, results, unresolved findings, risks and follow-up review under [CONTRIBUTING.md §11](../../../CONTRIBUTING.md). Leave final acceptance to the maintainer.

Apply the [next skill guidance](../../../docs/workflows/agentic-development.md#next-skill). If follow-up review is needed, suggest `$stratum-review` in a separate session with the revised baseline. Otherwise follow the remaining acceptance steps.
