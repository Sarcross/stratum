# Stratum Agentic Development Workflow

## 1. Purpose

This document describes the operational workflow used for agent-assisted development of Stratum. The workflow establishes a consistent progression from task definition through implementation planning, autonomous implementation, independent review, validation, and human acceptance. It is intended to support continuity across development sessions while preserving human architectural authority and source control ownership.

## 2. Governing Documentation

The workflow must be interpreted alongside:

- [Agent Instructions](../../AGENTS.md)
- [Contribution Guidelines](../../CONTRIBUTING.md)
- [Architecture](../architecture.md)
- [Architecture Decision Records](../adr/index.md)
- [Development Standards](../development-standards.md)
- [Security](../security.md)
- [Testing](../testing.md)
- [Development Roadmap](../roadmap.md)
- [Implementation Plans](../plans/index.md)
- [Component Contracts](../contracts/index.md)

## 3. Task Lifecycle

The standard task lifecycle is:

```mermaid
flowchart TD
    A[Define GitHub Issue] --> B[Create Working Branch]
    B --> C[Investigate Task]
    C --> D{Contract Established?}
    D -->|No| E[Propose Component Contract]
    E --> F[Human Contract Acceptance]
    F --> G[Prepare Implementation Plan]
    D -->|Yes| G
    G --> H{Human Plan Approval}
    H -->|Revision Required| G
    H -->|Approved| I[Implement Code and Tests]
    I --> J[Execute Authorized Validation]
    J --> K[Prepare Implementation Handoff]
    K --> L[Independent Review]
    L --> M{Blocking Findings?}
    M -->|Yes| N[Remediate Findings]
    N --> J
    M -->|No| O[Required Integration Testing]
    O --> P{Human Acceptance}
    P -->|Further Work Required| N
    P -->|Accepted| Q[Commit and Integrate]
```

Stages may be combined for small tasks where appropriate.

## 4. Session Continuity

Agent sessions may end before an implementation task is complete. A subsequent agent must inspect the actual repository state before relying on the previous handoff. Do not assume that uncommitted changes remain identical between sessions. Before ending an incomplete session, the implementing agent should update the implementation plan with:

- Current implementation stage
- Completed work
- Outstanding work
- Materially affected files
- Last observed validation results
- Known defects
- Unresolved decisions
- Relevant environmental limitations
- Recommended next action

## 5. Repository-Local Codex Skills

Use the [Codex skill catalogue](prompts.md) to select a workflow, supply its context and invoke it in the repository.

### Next skill

When the requested work succeeds and you recommend no further changes, end with one applicable `$stratum-…` invocation and enough known context to use it. State any required human action or validation first. Suggest only. Never invoke a skill or infer approval from a suggestion.

Choose the next unfinished step in §3. Skip completed steps. If there are findings, failed checks, blockers or recommended revisions, report what needs attention instead. If no skill applies, finish with the remaining human action, if any. Keep suggestions outside copyable drafts and omit them when the user requests only the artifact.
