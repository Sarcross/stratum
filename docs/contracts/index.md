# Stratum Component Contracts

## 1. Purpose

Component contracts define the responsibilities, interfaces,
behavioural requirements, and operational guarantees of
Stratum components.

Contracts establish what a component must accomplish without
unnecessarily prescribing its internal implementation.

They provide a stable reference for:

- Implementation planning.
- Component development.
- Integration between components.
- Automated testing.
- Independent review.
- Safe refactoring.
- Future maintenance.
- Agent-assisted development.

Component contracts are version-controlled project artifacts.

## 2. Relationship to Architecture

Architecture Decision Records establish significant architectural
decisions and their motivating context.

Component contracts translate applicable architectural decisions
into concrete component-level requirements.

A component contract must not independently override an
accepted architectural decision.

If a proposed contract conflicts with an accepted ADR,
the conflict must be resolved through appropriate architectural
review and human approval.

The architectural overview describes component relationships.

Contracts describe the observable behaviour and interfaces
of individual components.

## 3. Relationship to Implementation Plans

Component contracts define what must be implemented.

Implementation plans define how an approved development task
will implement or modify that behaviour.

A component may have multiple implementation plans over
its lifetime.

The component contract should remain applicable across those
implementation tasks unless the required behaviour changes.

Implementation plans must not silently redefine a component
contract.

Material contract changes require human approval.

## 4. Contract Scope

Contracts may define:

- Component responsibilities.
- Explicit non-responsibilities.
- Execution context.
- Preconditions.
- Inputs.
- Outputs.
- Public interfaces.
- Configuration requirements.
- Internal and external dependencies.
- Observable behaviour.
- Execution lifecycle.
- Failure behaviour.
- Exit-status semantics.
- Resource ownership.
- Security invariants.
- Safe re-execution expectations.
- Compatibility requirements.
- Verification requirements.
- Known limitations.

The required level of detail depends on component complexity
and the consequences of incorrect behaviour.

## 5. When a Contract Is Required

Contracts should be established for significant architectural
components and interfaces.

Examples include:

- Standalone bootstrapper.
- Provisioning orchestrator.
- Shared package management library.
- Shared logging library.
- Shared user interface library.
- Platform detection functionality.
- Provisioning module interface.
- Configuration representation.
- Release artifact layout.
- Release packaging functionality.

Not every internal function requires an independent contract.

Internal helper behaviour may be documented through source
comments, tests, or the contract of its owning component.

Avoid creating contracts solely to populate an anticipated
repository hierarchy.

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

Contract identifiers should communicate component responsibility.

Unlike implementation plans and ADRs, component contracts do
not require sequential numeric identifiers.

## 7. Contract Location

Component contracts reside in:

    docs/contracts/

The reusable component contract template is:

    docs/contracts/template.md

New contracts should follow the template while adapting the
level of detail to their component.

Sections that are not applicable should be identified
explicitly.

## 8. Contract Register

| Identifier | Component | Document | Status |
|---|---|---|---|
| - | No component contracts established | - | - |

Update the register when contracts are introduced or their
status changes.

The template is not a component contract.

## 9. Anticipated Contracts

The following contracts are anticipated based on the current
architecture.

Their inclusion does not establish approved requirements or
authorize implementation.

| Proposed Contract | Responsibility |
|---|---|
| Bootstrapper | Standalone bootstrap execution and lifecycle |
| Orchestrator | Framework initialization and provisioning coordination |
| Shared Libraries | Common library loading and interface conventions |
| Provisioning Modules | Module interfaces and behavioural expectations |
| Release Artifact | Archive structure and distribution requirements |
| Configuration Model | Unified configuration representation and validation |

Additional contracts may be introduced when justified by
implementation requirements.

Shared library contracts may initially be consolidated and
separated later if their complexity warrants it.

## 10. Contract Status Definitions

| Status | Meaning |
|---|---|
| Draft | Incomplete or under initial investigation |
| Proposed | Ready for human review |
| Accepted | Approved component requirements |
| Deprecated | No longer recommended for new implementation |
| Superseded | Replaced by another contract |
| Retired | Component or interface is no longer supported |

An accepted contract describes approved requirements.

It does not imply that the component has been implemented
or validated.

Implementation status must be tracked separately.

## 11. Contract Lifecycle

### 11.1 Investigation

Identify:

- Component responsibility.
- Applicable architectural decisions.
- Existing implementation.
- Related components.
- Required interfaces.
- Dependencies.
- Security implications.
- Relevant operational constraints.

Identify ambiguities and unresolved requirements.

### 11.2 Proposal

Prepare a proposed contract describing the required observable
behaviour.

The proposal should identify requirements clearly enough
to support implementation and testing.

Avoid unnecessarily prescribing internal algorithms or
implementation structures.

### 11.3 Acceptance

The human maintainer reviews and accepts the proposed contract.

Agents must not independently accept component contracts.

Acceptance establishes the requirements that subsequent
implementation must satisfy.

### 11.4 Implementation

Implementation plans reference the applicable accepted
contract or approved subset of its requirements.

A component may be implemented incrementally.

Partial implementation must not be represented as satisfying
the complete contract.

### 11.5 Maintenance

Contracts should remain current as approved component
requirements evolve.

Implementation discoveries may identify a need to refine
the contract.

Material changes require human approval.

### 11.6 Retirement

When a component or interface is replaced or removed,
record the appropriate contract status and replacement
reference where applicable.

Preserve historical context through version control and
relevant architectural records.

## 12. Requirement Language

Contracts should distinguish mandatory requirements from
recommendations and optional behaviour.

The following terms establish consistent requirement language:

| Term | Meaning |
|---|---|
| MUST | Mandatory requirement |
| MUST NOT | Prohibited behaviour |
| SHOULD | Recommended behaviour unless a justified exception exists |
| SHOULD NOT | Discouraged behaviour unless a justified exception exists |
| MAY | Permitted but optional behaviour |

These terms should be used deliberately.

Avoid treating every implementation preference as a mandatory
contractual requirement.

A deviation from a SHOULD requirement should be justified
when it materially affects behaviour or maintainability.

A deviation from a MUST requirement requires an approved
contract change or explicit authorized exception.

## 13. Requirement Identification

Significant contractual requirements should have stable
identifiers where traceability is useful.

Use the following general format:

    COMPONENT-NNN

Examples:

    BOOTSTRAP-001
    BOOTSTRAP-002
    ORCHESTRATOR-001
    RELEASE-001

The component prefix should identify the owning contract.

Requirement identifiers should remain stable across ordinary
documentation revisions.

Do not reuse an identifier for a materially different
requirement.

Implementation plans and tests may reference contract
requirement identifiers.

Not every explanatory statement requires an identifier.

## 14. Interface Documentation

Public component interfaces should identify:

- Interface name.
- Purpose.
- Invocation or calling convention.
- Required inputs.
- Optional inputs.
- Accepted values.
- Preconditions.
- Output behaviour.
- Exit or return status.
- Side effects.
- Ownership responsibilities.
- Relevant compatibility guarantees.

Interfaces may include:

- Executable entry points.
- Shell functions.
- Environment variables.
- Configuration values.
- File layouts.
- Inter-component data representations.
- Module entry points.

An internal helper does not become a supported public
interface merely because another implementation file can
access it.

Supported interfaces must be identified deliberately.

## 15. Behavioural Requirements

Contracts should describe observable component behaviour.

Examples include:

- Required actions.
- Prohibited actions.
- State transitions.
- Preconditions and postconditions.
- Failure handling.
- Resource cleanup.
- Safe re-execution.
- Interaction with other components.

Requirements should be sufficiently specific to support
verification.

Avoid vague requirements that cannot be evaluated meaningfully.

## 16. Security Invariants

Security-sensitive components should identify invariants
that must remain true throughout execution.

Examples include:

- Ordinary framework execution remains unprivileged.
- Temporary artifacts remain within an owned workspace.
- Credentials are not stored.
- Unsafe archive entries prevent framework execution.
- Package authentication is not bypassed.
- Existing user data is not unintentionally removed.

Security invariants should remain consistent with
[Security](../security.md) and applicable ADRs.

A successful primary operation does not justify violation
of a security invariant.

## 17. Resource Ownership

Components should define ownership of resources they create,
consume, or modify.

Relevant resources may include:

- Temporary directories.
- Downloaded artifacts.
- Persistent files.
- Background processes.
- Configuration files.
- Log files.
- Package manager operations.
- User-owned directories.

Contracts should identify:

- The responsible component.
- Expected resource lifetime.
- Cleanup responsibilities.
- Persistence expectations.
- Relevant failure behaviour.

Resource ownership must not be ambiguous between cooperating
components.

## 18. Failure and Exit Behaviour

Contracts should identify how failures are communicated
to calling components or users.

Where relevant, define:

- Successful outcomes.
- Recoverable failures.
- Fatal failures.
- Cancellation.
- Interruption.
- Child process failures.
- Cleanup failures.
- Exit-status propagation.

Do not introduce unnecessary custom exit codes where ordinary
shell exit-status conventions are sufficient.

Distinct exit statuses should be documented when callers
need to distinguish between outcomes.

## 19. Safe Re-Execution

Contracts must identify safe re-execution requirements
where applicable.

Consider:

- Existing installations.
- Existing configuration.
- Previously created resources.
- Partially completed execution.
- Interrupted operations.
- User-modified state.
- Repeated execution.

Strict desired-state reconciliation is not required.

Automatic deprovisioning is outside the initial scope.

Contracts must not promise transactional rollback unless
such functionality is explicitly implemented and validated.

## 20. Verification Requirements

Contracts should identify how mandatory requirements can
be verified.

Verification may include:

- Source inspection.
- Syntax validation.
- Static analysis.
- Unit testing.
- Mocked functional testing.
- Integration testing.
- Manual terminal interaction.
- Security review.

Security-sensitive and lifecycle-sensitive behaviour should
receive appropriate failure-path validation.

Verification requirements should describe the behaviour
to be established rather than unnecessarily prescribe
individual test implementations.

## 21. Contract Evolution

Accepted contracts may evolve as requirements become clearer.

Ordinary editorial corrections do not require a new contract.

Material changes to required behaviour, supported interfaces,
security boundaries, or component responsibilities require
human approval.

Changes that materially alter an accepted architectural
decision must follow ADR governance.

Implementation plans should reference the applicable contract
requirements at the time of approval.

Historical implementation plans must not silently redefine
current component requirements.

## 22. Contract Maintenance Responsibilities

The planning agent or contributor may prepare proposed
component contracts.

The implementing agent must follow accepted requirements
and report conflicts or implementation discoveries.

The independent review agent should evaluate implementation
against applicable contracts.

The human maintainer retains authority over contract acceptance
and material requirement changes.

## 23. Related Documentation

- [Component Contract Template](template.md)
- [Implementation Plans](../plans/index.md)
- [Architecture](../architecture.md)
- [Architecture Decision Records](../adr/index.md)
- [Development Roadmap](../roadmap.md)
- [Development Standards](../development-standards.md)
- [Security](../security.md)
- [Testing](../testing.md)
- [Agent Instructions](../../AGENTS.md)
