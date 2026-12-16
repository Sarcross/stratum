# Stratum Component Contracts

## 1. Purpose

Component contracts define the responsibilities, interfaces, behavioural requirements, and operational guarantees of Stratum components. Contracts establish what a component must accomplish without unnecessarily prescribing its internal implementation. Component contracts are version-controlled project artifacts.

## 2. Relationship to Architecture

Architecture Decision Records establish significant architectural decisions and their motivating context. Component contracts translate applicable architectural decisions into concrete component-level requirements.

## 3. Relationship to Implementation Plans

Component contracts define what must be implemented. Implementation plans define how an approved development task will implement or modify that behaviour. A component may have multiple implementation plans over its lifetime.

## 4. Contract Scope

Contracts may define:

- Component responsibilities
- Explicit non-responsibilities
- Execution context
- Preconditions
- Inputs
- Outputs
- Public interfaces
- Configuration requirements
- Internal and external dependencies
- Observable behaviour
- Execution lifecycle
- Failure behaviour
- Exit-status semantics
- Resource ownership
- Security invariants
- Safe re-execution expectations
- Compatibility requirements
- Verification requirements
- Known limitations

## 5. When a Contract Is Required

Contracts should be established for significant architectural components and interfaces. Not every internal function requires an independent contract. Internal helper behaviour may be documented through source comments, tests, or the contract of its owning component. Avoid creating contracts solely to populate an anticipated repository hierarchy.

## 6. Contract Naming Convention

Contract filenames use descriptive lowercase kebab-case.

Examples:

    bootstrap.md
    orchestrator.md
    package-management.md
    provisioning-modules.md
    release-artifact.md

Contracts use stable descriptive identifiers.

Examples:

    CONTRACT-BOOTSTRAP
    CONTRACT-ORCHESTRATOR
    CONTRACT-PACKAGE-MANAGEMENT
    CONTRACT-PROVISIONING-MODULES
    CONTRACT-RELEASE-ARTIFACT

## 7. Contract Location

Component contracts reside in:

    docs/contracts/

The reusable component contract template is:

    docs/contracts/template.md

New contracts should follow the template while adapting the level of detail to their component. Sections that are not applicable should be identified explicitly.

## 8. Contract Register

| Identifier | Component | Document | Status |
|---|---|---|---|
| CONTRACT-BOOTSTRAP | Standalone bootstrapper | [bootstrap.md](bootstrap.md) | Accepted |
| CONTRACT-UI | Shared user interface library | [ui.md](ui.md) | Accepted |
| CONTRACT-ORCHESTRATOR | Provisioning orchestrator | [orchestrator.md](orchestrator.md) | Accepted |
| CONTRACT-BOOTSTRAP and CONTRACT-ORCHESTRATOR | Approved amendments for PLAN-0006 | [simplification.md](simplification.md) | Accepted |

Update the register when contracts are introduced or their status changes. The template is not a component contract.

## 9. Contract Status Definitions

| Status | Meaning |
|---|---|
| Draft | Incomplete or under initial investigation |
| Proposed | Ready for human review |
| Accepted | Approved component requirements |
| Deprecated | No longer recommended for new implementation |
| Superseded | Replaced by another contract |
| Retired | Component or interface is no longer supported |

## 10. Contract Lifecycle

- Investigation
- Proposal
- Acceptance
- Implementation
- Maintenance
- Retirement

## 11. Requirement Language

The following terms establish consistent requirement language:

| Term | Meaning |
|---|---|
| MUST | Mandatory requirement |
| MUST NOT | Prohibited behaviour |
| SHOULD | Recommended behaviour unless a justified exception exists |
| SHOULD NOT | Discouraged behaviour unless a justified exception exists |
| MAY | Permitted but optional behaviour |

These terms should be used deliberately. Avoid treating every implementation preference as a mandatory contractual requirement. A deviation from a SHOULD requirement should be justified when it materially affects behaviour or maintainability. A deviation from a MUST requirement requires an approved contract change or explicit authorized exception.

## 12. Requirement Identification

Significant contractual requirements should have stable identifiers where traceability is useful. Not every explanatory statement requires an identifier.

Use the following general format:

    COMPONENT-NNN

Examples:

    BOOTSTRAP-001
    BOOTSTRAP-002
    ORCHESTRATOR-001
    RELEASE-001

## 13. Interface Documentation

Public component interfaces should identify:

- Interface name
- Purpose
- Invocation or calling convention
- Required inputs
- Optional inputs
- Accepted values
- Preconditions
- Output behaviour
- Exit or return status
- Side effects
- Ownership responsibilities
- Relevant compatibility guarantees

## 14. Behavioural Requirements

Contracts should describe observable component behaviour.

Examples include:

- Required actions
- Prohibited actions
- State transitions
- Preconditions and postconditions
- Failure handling
- Resource cleanup
- Safe re-execution
- Interaction with other components

## 15. Security Invariants

Security-sensitive components should identify invariants that must remain true throughout execution. Security invariants should remain consistent with [Security](../security.md) and applicable ADRs.

## 16. Resource Ownership

Components should define ownership of resources they create, consume, or modify.

Relevant resources may include:

- Temporary directories
- Downloaded artifacts
- Persistent files
- Background processes
- Configuration files
- Log files
- Package manager operations
- User-owned directories

Contracts should identify:

- The responsible component
- Expected resource lifetime
- Cleanup responsibilities
- Persistence expectations
- Relevant failure behaviour

## 17. Failure and Exit Behaviour

Contracts should identify how failures are communicated to calling components or users.

Where relevant, define:

- Successful outcomes
- Recoverable failures
- Fatal failures
- Cancellation
- Interruption
- Child process failures
- Cleanup failures
- Exit-status propagation

## 18. Safe Re-Execution

Contracts must identify safe re-execution requirements where applicable.

Consider:

- Existing installations
- Existing configuration
- Previously created resources
- Partially completed execution
- Interrupted operations
- User-modified state
- Repeated execution

## 19. Verification Requirements

Contracts should identify how mandatory requirements can be verified. Verification requirements should describe the behaviour to be established rather than unnecessarily prescribe individual test implementations.

Verification may include:

- Source inspection
- Syntax validation
- Static analysis
- Unit testing
- Integration testing
- Manual terminal interaction

## 20. Related Documentation

- [Component Contract Template](template.md)
- [Implementation Plans](../plans/index.md)
- [Architecture](../architecture.md)
- [Architecture Decision Records](../adr/index.md)
- [Development Roadmap](../roadmap.md)
- [Development Standards](../development-standards.md)
- [Security](../security.md)
- [Testing](../testing.md)
- [Agent Instructions](../../AGENTS.md)
