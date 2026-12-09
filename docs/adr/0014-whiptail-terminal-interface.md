# ADR-014: Whiptail Terminal Interface

## Status

Accepted

## Context

Stratum requires an interactive interface for selecting provisioning
components, presenting information, confirming operations, and
communicating execution progress.

A graphical interface would introduce additional dependencies
and restrict usability on systems without a desktop environment.

A conventional command-line interface alone may provide a less
structured experience for interactive component selection.

Whiptail provides lightweight terminal-based dialogs suitable
for shell-driven provisioning workflows.

## Decision

Stratum will use Whiptail as its initial interactive terminal
user interface.

Whiptail will be installed during the bootstrap process.

The interface may provide:

- Informational dialogs.
- Confirmation prompts.
- Component selection checklists.
- Configuration menus.
- User input dialogs.
- Provisioning progress indicators.
- Error notifications.
- Execution summaries.

Whiptail operations will be encapsulated within a shared user
interface library.

Provisioning modules should not directly depend on Whiptail
or manage their own interactive terminal dialogs.

The orchestration layer will coordinate user interaction and
provisioning execution.

Progress indicators should reflect actual execution state rather
than fabricated completion percentages.

The user interface architecture must accommodate future unattended
execution without requiring substantial changes to provisioning
modules.

## Consequences

### Positive

- Provides a structured interactive provisioning experience.
- Avoids graphical desktop dependencies.
- Supports terminal-based environments.
- Introduces relatively lightweight dependencies.
- Centralizes user interface behaviour.
- Supports separation between interaction and provisioning logic.

### Negative

- Requires a compatible interactive terminal.
- Introduces an additional bootstrap dependency.
- Terminal dimensions may affect interface presentation.
- Cancellation and interruption require explicit handling.
- Progress reporting requires coordination with execution state.

Whiptail is the initial presentation mechanism rather than a
dependency of individual provisioning modules.
