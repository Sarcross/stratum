# Stratum Development Roadmap

## 1. Purpose

This document establishes the development direction, milestones, release objectives, and implementation priorities for Stratum. The roadmap describes the intended progression of the project rather than a fixed delivery schedule. GitHub Issues constitute the authoritative task backlog. Repository implementation plans provide detailed technical context for approved development tasks.

## 2. Authoritative Project Context

The roadmap must be interpreted alongside the following documents:

- [Project Overview](../README.md)
- [Architecture](architecture.md)
- [Architecture Decision Records](adr/index.md)
- [Development Standards](development-standards.md)
- [Security](security.md)
- [Testing](testing.md)
- [Contribution Guidelines](../CONTRIBUTING.md)
- [Agent Instructions](../AGENTS.md)
- [Implementation Plans](plans/index.md)
- [Component Contracts](contracts/index.md)

Accepted architectural decisions remain authoritative.

## 3. Milestone Status Definitions

| Status | Meaning |
|---|---|
| Planned | Identified but not yet ready for implementation |
| Ready | Prerequisites established and work may be planned |
| In Progress | Development activities are underway |
| Blocked | Progress depends on an unresolved prerequisite |
| In Review | Implementation is undergoing validation or review |
| Complete | Applicable exit criteria have been satisfied and accepted |
| Deferred | Intentionally postponed |
| Cancelled | No longer intended for implementation |

Milestone completion requires human acceptance. Agents may report observed progress and recommend status changes but must not independently declare final milestone acceptance.

## 4. Current Project Status

- The maintainer accepted [Stratum 0.1.0](https://github.com/Sarcross/stratum/releases/tag/0.1.0), M2 and M4 on 2026-12-16.
- M0 through M4, including M1.1, are complete for the proof of architecture.
- [Release evidence](../tests/integration/bootstrap.md#follow-up-record) covers the published archive and the limits of recorded guest testing.
- v0.2.0 is the next proposed release. Its scope awaits approval.

## 6. Milestone Register

| ID | Milestone | Status |
|---|---|---|
| M0 | Architecture and decision records | Complete |
| M1 | Repository foundation | Complete |
| M1.1 | Agentic development readiness | Complete |
| M2 | Bootstrapper | Complete |
| M3 | Shared libraries | Complete |
| M4 | Provisioning orchestrator | Complete |
| M5 | Functional provisioning modules | Planned |
| M6 | Testing and recovery | Planned |
| M7 | Release automation | Planned |
| M8 | Platform compatibility validation | Planned |

Milestone identifiers are stable references. Milestones may be developed incrementally or in parallel where their dependencies permit. Testing is performed throughout implementation rather than deferred exclusively to M6.

## 7. Milestone Definitions

### M0 - Architecture and Decision Records

#### Objective

Establish the fundamental architectural direction and constraints
of Stratum.

#### Deliverables

- Project identity.
- Architectural overview.
- Accepted Architecture Decision Records.
- Initial implementation scope.
- Platform and distribution constraints.

#### Exit Criteria

- Fundamental architectural decisions are documented.
- Architectural decisions have been accepted by the maintainer.
- The initial project scope is established.

#### Status

Complete.

### M1 - Repository Foundation

#### Objective

Establish the source control repository and foundational project
documentation.

#### Deliverables

- GitHub repository.
- Project README.
- MIT License.
- Version identifier.
- Git attributes.
- Git ignore rules.
- Architecture documentation.
- ADR register.

#### Exit Criteria

- Repository is available.
- Foundational project documentation exists.
- Repository conventions are established.
- Architectural documentation is version-controlled.

#### Status

Complete.

### M1.1 - Agentic Development Readiness

#### Objective

Establish durable project context, development governance,
implementation planning conventions, and agent operating
boundaries.

#### Deliverables

- Root AGENTS.md.
- Contribution guidelines.
- Development standards.
- Security requirements.
- Testing strategy.
- Project roadmap.
- Implementation plan conventions.
- Component contract conventions.
- Reusable agent workflow instructions.
- GitHub Issue templates.
- Pull request template.
- WSL-based development workflow.

#### Exit Criteria

- Agent authorization boundaries are documented.
- Development and integration testing environments are distinguished.
- Implementation planning conventions are established.
- Component contract conventions are established.
- Independent review requirements are established.
- Task tracking and source control responsibilities are documented.
- A new agent session can discover the relevant project context.
- The maintainer accepts the development workflow.

#### Dependencies

- M0.
- M1.

### M2 - Bootstrapper

#### Objective

Implement a lightweight standalone bootstrapper capable of
establishing the minimum environment required to retrieve and
execute the Stratum provisioning framework.

#### Deliverables

- POSIX-compatible bootstrap entry point.
- Platform and execution prerequisite validation.
- Initial sudo authentication.
- Temporary sudo authorization keep-alive.
- Bootstrap dependency installation.
- APT-Fast reuse or verified installation under [ADR-017](adr/0017-host-package-policy.md).
- Whiptail installation.
- Automatic Guest Additions installation on detected Ubuntu VirtualBox guests under [ADR-016](adr/0016-virtualbox-guest-additions.md).
- Latest release artifact retrieval.
- Archive validation and safe extraction.
- Provisioning entry-point execution.
- Temporary resource cleanup.
- Exit-status propagation.
- Relevant automated tests.

#### Exit Criteria

- Bootstrapper operates independently of the repository.
- Bootstrapper uses POSIX-compatible shell syntax.
- Missing prerequisites are handled appropriately.
- Administrative operations use targeted sudo.
- APT-Fast and Whiptail are established successfully.
- Release retrieval follows the latest-only distribution policy.
- Invalid or unsafe archives prevent framework execution.
- Temporary resources are cleaned up appropriately.
- Relevant failure paths have been validated.
- Safe re-execution has been evaluated.
- Independent review has been completed.

#### Acceptance

The maintainer accepted M2 on 2026-12-16, including the
[PLAN-0006](plans/0006-simplified-bootstrap-and-setup.md) refactor.
The latest release endpoint serves the expected framework archive.

#### Dependencies

- M1.1.
- [CONTRACT-BOOTSTRAP](contracts/bootstrap.md), accepted.
- [PLAN-0002](plans/0002-bootstrapper.md), accepted.

### M3 - Shared Libraries

#### Objective

Establish reusable framework functionality supporting orchestration
and functional provisioning modules.

#### Potential Deliverables

- Common utility functions.
- Centralized logging.
- Platform detection.
- Package management abstraction.
- Whiptail interface abstraction.
- Shared validation functionality.

#### Exit Criteria

- Implemented libraries expose documented interfaces.
- Shared functionality is not unnecessarily duplicated.
- Libraries respect their intended shell compatibility boundaries.
- Relevant unit and functional tests pass.
- Libraries do not perform undocumented operations when sourced.
- Independent review has been completed.

#### Dependencies

- M1.1.
- Applicable component contracts and implementation plans.

Libraries should be introduced as required by actual framework
functionality.

#### Acceptance

The maintainer accepted M3 on 2026-12-14. The v0.1.0 scope was limited
to the [shared UI library](contracts/ui.md) needed by M4.
[PLAN-0004](plans/0004-shared-ui-library.md) records the automated checks,
Lubuntu validation and independent review. Other libraries remain deferred
until a framework component needs them.

### M4 - Provisioning Orchestrator

#### Objective

Implement the central entry point and execution coordination
mechanism for the provisioning framework.

#### Potential Deliverables

- Framework initialization.
- Version identification.
- Shared library initialization.
- Whiptail welcome interface.
- Interactive component selection.
- Unified internal configuration model.
- Configuration validation.
- Module execution coordination.
- Failure handling.
- Execution summaries.

#### Exit Criteria

- Framework initialization is predictable.
- Configuration is independent of its input mechanism.
- Presentation and provisioning logic remain separated.
- Module execution follows documented contracts.
- Failure and cancellation are handled explicitly.
- Relevant validation passes.
- Independent review has been completed.

#### Dependencies

- M1.1.
- M3 shared UI library under [CONTRACT-UI](contracts/ui.md), complete.
- [Orchestrator contract](contracts/orchestrator.md) and accepted [PLAN-0005](plans/0005-provisioning-orchestrator.md) and [PLAN-0006](plans/0006-simplified-bootstrap-and-setup.md).

#### Acceptance

The maintainer accepted M4 on 2026-12-16 for v0.1.0. Its scope covers
initialization, version reporting, one Whiptail welcome dialog and exit
handling. Interactive component selection and module execution remain
future work.

### M5 - Functional Provisioning Modules

#### Objective

Introduce actual development environment installation and
configuration functionality.

#### Potential Module Categories

- Core development utilities.
- Build toolchains.
- Language runtimes.
- Development editors.
- Container tooling.
- Database tooling.
- Shell configuration.
- User environment configuration.

#### Exit Criteria

For each implemented module:

- Functional scope is documented.
- Dependencies are identified.
- Module behaviour follows its contract.
- Package acquisition uses shared framework functionality.
- Safe re-execution is supported.
- Existing user data and configuration are preserved.
- Relevant tests and verification procedures exist.
- Independent review and human acceptance are completed.

#### Dependencies

- Applicable shared libraries.
- Applicable orchestration functionality.
- Approved module requirements and implementation plans.

Specific development tools have not yet been selected.

The potential module categories do not authorize their
implementation without an approved task.

### M6 - Testing and Recovery

#### Objective

Establish confidence in the complete framework execution
lifecycle, including failure handling and recovery behaviour.

#### Potential Deliverables

- Centralized validation entry point.
- Shell syntax validation.
- ShellCheck integration.
- Formatting validation.
- Unit testing infrastructure.
- Mocked functional testing.
- Failure injection tests.
- Integration testing procedures.
- Safe re-execution validation.
- Cleanup and recovery validation.

#### Exit Criteria

- Required automated checks pass.
- Representative failure paths have been exercised.
- Temporary resources and background processes are managed safely.
- Actual integration testing has been performed on an appropriate
  disposable target.
- Validation limitations are documented.
- Blocking review findings have been resolved.

#### Dependencies

- Components relevant to the selected release scope.

Testing infrastructure should be developed alongside implementation.

M6 consolidates lifecycle-level validation and does not replace
component-level testing.

### M7 - Release Automation

#### Objective

Establish repeatable packaging and publication of versioned
Stratum release artifacts.

#### Potential Deliverables

- Release packaging utility.
- Release archive layout contract.
- GitHub Actions validation workflow.
- GitHub Actions release workflow.
- Version and tag consistency validation.
- Release artifact validation.
- Release documentation.
- Human-controlled release authorization.

#### Exit Criteria

- Release artifacts can be generated consistently.
- Required framework files are included.
- Development-only resources are excluded where appropriate.
- Archive contents satisfy the release contract.
- Version metadata matches the intended release.
- The latest-release endpoint serves the expected artifact.
- Release publication remains human-authorized.

#### Dependencies

- Applicable bootstrapper and framework components.
- Applicable release packaging contract.
- Relevant validation infrastructure.

Use the [manual v0.1.0 procedure](../tests/integration/bootstrap.md#prepare-the-first-release) until release automation is available.

### M8 - Platform Compatibility Validation

#### Objective

Validate Stratum against additional Debian-based operating
systems and release configurations.

#### Potential Deliverables

- Platform compatibility matrix.
- Debian integration testing.
- Ubuntu integration testing.
- Additional Ubuntu derivative testing.
- Minimal installation testing.
- Architecture-specific validation where applicable.
- Documented platform limitations.

#### Exit Criteria

- Compatibility claims are supported by observed test results.
- Distribution-specific differences are documented.
- Unsupported environments are identified accurately.
- Platform detection behaves predictably.
- Known compatibility limitations are communicated.

#### Dependencies

- Relevant implemented and validated framework functionality.

Platform family membership alone does not establish compatibility.

## 8. Release Roadmap

Release objectives identify intended functionality rather than
guaranteed delivery dates.

Future release scope may change as requirements become clearer.

### v0.1.0 - Proof of Architecture

#### Objective

Demonstrate that the fundamental Stratum architecture and
distribution lifecycle function correctly.

#### Required Scope

- Repository foundation.
- Agentic development governance.
- Standalone POSIX-compatible bootstrapper.
- Platform validation.
- Temporary sudo authorization lifecycle.
- Bootstrap dependency installation.
- APT-Fast reuse or verified installation under [ADR-017](adr/0017-host-package-policy.md).
- Whiptail availability.
- Latest release retrieval.
- Archive validation and extraction.
- Minimal provisioning entry point.
- Whiptail welcome dialog only.
- Cleanup and exit-status propagation.
- Relevant automated and integration validation.
- Safe re-execution validation.
- Published release artifact. Verify VERSION contains exactly one numeric dotted triple with an optional final LF before packaging.

#### Non-Goals

- Interactive component selection.
- Comprehensive development environment provisioning.
- Full provisioning module catalog.
- Predefined environment profiles.
- Persistent configuration import and export.
- Unattended provisioning.
- Historical release selection.
- Non-Debian platform support.
- Comprehensive cross-distribution compatibility certification.
- Cryptographically signed release infrastructure.

#### Acceptance

The release must demonstrate successful execution of the
complete bootstrap lifecycle against an appropriate Lubuntu
test environment.

Required validation and independent review must be completed.

Known limitations must be documented.

Release publication requires human authorization.

The maintainer accepted v0.1.0 on 2026-12-16. The published GitHub
tag is [`0.1.0`](https://github.com/Sarcross/stratum/releases/tag/0.1.0).
See the [release record](../tests/integration/bootstrap.md#follow-up-record)
for the verified download and available validation evidence.

### v0.2.0 - Framework Foundation

#### Proposed Objective

Establish the shared library and orchestration functionality
required for initial functional provisioning modules.

#### Potential Scope

- Shared logging.
- Shared package management.
- Shared platform detection.
- Shared terminal interface.
- Internal configuration representation.
- Interactive component selection.
- Initial module execution contract.
- Centralized validation tooling.

The exact release scope remains subject to future approval.

### Subsequent Releases

Potential future release objectives include:

- Initial development environment provisioning modules.
- Expanded development tool support.
- Improved verification and diagnostics.
- Predefined environment profiles.
- Persistent configuration.
- Unattended provisioning.
- Expanded platform compatibility.
- Enhanced release verification.

Version assignments will be determined as release scope
becomes established.

### v1.0.0 - Stable Release

A stable release will require an explicitly established
functional scope, supported platform definition, documented
interfaces, and sufficient validation evidence.

The project does not currently define a delivery date or
complete acceptance criteria for v1.0.0.

## 9. Implementation Prioritization

Implementation should generally prioritize:

1. Foundational execution requirements.
2. Security-sensitive lifecycle behaviour.
3. Shared functionality required by approved components.
4. Functional provisioning capabilities.
5. Automation and convenience improvements.
6. Expanded compatibility.

## 10. Roadmap Maintenance

The roadmap should be updated when:

- Release objectives change.
- Milestones are accepted or deferred.
- Material dependencies are identified.
- Project priorities change.
- Architectural decisions affect planned functionality.

## 11. Development Handoff

Before beginning a new implementation task:

1. Identify the relevant GitHub Issue.
2. Identify the applicable milestone and release objective.
3. Consult the relevant architectural decisions.
4. Identify or establish the applicable component contract.
5. Prepare an implementation plan.
6. Obtain human approval.
7. Implement and validate within the approved scope.

Implementation plan conventions are documented in
[Implementation Plans](plans/index.md).

Component contract conventions are documented in
[Component Contracts](contracts/index.md).
