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

## 5. Reusable Prompts

Reusable prompts for the principal agent workflows are maintained in [Agent Prompts](prompts.md).