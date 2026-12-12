---
name: stratum-plan
description: Orient within Stratum, investigate a task, propose a component contract or prepare an implementation plan before approval.
---

Follow [AGENTS.md](../../../AGENTS.md). Select only the requested stage. Clarify ambiguous intent before writing.

- **Orientation** — Read only. Summarize maturity, architecture constraints, current [milestone](../../../docs/roadmap.md), active plans, implementation and test infrastructure, execution limits, gaps and next action. Keep discovery proportional.
- **Investigation** — For the task or issue, separate observations from assumptions. Identify the problem, existing behaviour, affected components, requirements, options, dependencies, compatibility, security and operational risks, validation, open questions and contract needs. Recommend the next step without making changes.
- **Contract** — Use the component and task to prepare a proposal under the [contract conventions and register](../../../docs/contracts/index.md) using the [contract template](../../../docs/contracts/template.md).
- **Plan** — Identify the task or issue, applicable contract and target milestone or release where known. Use the [plan template](../../../docs/plans/template.md) and [plan conventions and register](../../../docs/plans/index.md). Flag unmet prerequisites.

Register new proposals and status changes. Prepare both proposals together only when requested. Leave contract acceptance and plan approval to the maintainer. Stop before implementation.

Apply the [next skill guidance](../../../docs/workflows/agentic-development.md#next-skill). Suggest the next needed planning stage with `$stratum-plan`, or `$stratum-implement` once required approvals are in place.
