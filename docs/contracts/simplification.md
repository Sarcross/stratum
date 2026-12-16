# Approved amendments to the bootstrap and orchestrator contracts

Status **Accepted** · 2026-12-16 · [PLAN-0006](../plans/0006-simplified-bootstrap-and-setup.md)

These are revisions to two existing contracts. The maintainer accepted these changes with PLAN-0006. Preserve requirements outside these
changes, including [CONTRACT-UI](ui.md).

## [CONTRACT-BOOTSTRAP](bootstrap.md)

| Sections and requirements | Accepted replacement behaviour |
|---|---|
| §§6–7, 9, 12, 16, 19 · PRE-001, BOOTSTRAP-003/004/009/010, SEC-002, D4 | Apply [ADR-017](../adr/0017-host-package-policy.md). A working authenticated APT configuration is a host prerequisite. Stratum MUST use native authentication, forbid removals and limit automatic installation to missing named packages and their dependencies. Required dependency upgrades are allowed. APT failure MUST stop dependent work. Host policy, repository origin and candidate selection are delegated to APT. |
| §§7–9, 16, 19 · BOOTSTRAP-004/009, D4 | An existing administrator-managed APT-Fast in a trusted standard location satisfies the installation requirement. Stratum MUST preserve local configuration, use the trusted absolute executable path and stop on unsafe ownership, ambiguous partial state or command failure. Only new Stratum installs require the approved download pin and Stratum defaults. |
| §§9–10, 13, 19 · BOOTSTRAP-002, D3 | Keep initial authentication, periodic refresh and helper cleanup. Report refresh failure, allow unprivileged work to continue, and stop on a denied administrative command. Remove the requirement to abort solely because refresh stopped before handoff. |
| §§8.5, 9, 12, 19 · BOOTSTRAP-006, D2, SEC-004 | Retain pre-extraction inspection of all members, the existing exclusions for unsafe or ambiguous entries, private unprivileged extraction and validation of the resulting entry point and version file. A second complete inventory is optional. Keep support for additional safe framework files. |
| §§9–10, 13–15, 19 · BOOTSTRAP-007/008, D5 | Run setup once in the foreground. Return its observed status on ordinary completion. On a handled HUP, INT or TERM, stop further stages and return nonzero after foreground work settles. A signal directed only to bootstrap may be deferred. No immediate forwarding or precedence between simultaneous results is promised. Stop and reap the refresh helper and clean only owned resources. Report cleanup failures separately. |

Retain automatic Ubuntu VirtualBox guest support before release retrieval,
including preservation of manual Oracle installations (BOOTSTRAP-011).

## [CONTRACT-ORCHESTRATOR](orchestrator.md)

- **§§8.5, 9 · ORCHESTRATOR-002.** The producer supplies a single
  numeric dotted triple in VERSION. At runtime read the first line as
  data, allow a missing final newline and validate three ASCII decimal
  groups before reporting or displaying the value. Ignore subsequent
  lines. Exact byte validation, including detection of NUL bytes skipped
  by Bash, moves to release preparation. Never evaluate file contents.
- **§§9, 13–15 · ORCHESTRATOR-004–006.** Call the UI once in the
  foreground. Return 0 only for acknowledgement and 1 for ordinary
  initialization or UI failure. Escape, a failed dialog or handled
  interruption MUST stop progression. A handled signal returns nonzero.
  Preserve terminal settings and restore them on failure or interruption
  while the terminal is available. Wait for foreground use to end before
  returning. A parent-only signal may wait for the dialog to close.
  Remove exact first-signal precedence, immediate descendant termination
  and deadlines for unresponsive children.
- **§§7, 11–12.** Document coreutils stty for terminal recovery. Keep
  standard-user execution, release-local library loading, one synchronous
  UI call and no elevated operations.

## Verification for both contracts

Replace the exhaustive matrices in bootstrap §15.3 and orchestrator §16
with [PLAN-0006 §14](../plans/0006-simplified-bootstrap-and-setup.md#14-validation-evidence).
Check representative failures at the boundaries where files, privileges
or the terminal can be affected. Remove tests for withdrawn guarantees.
Keep independent review, a disposable Lubuntu check and evidence of a
published release before milestone closure. Earlier results remain historical.

## Acceptance record

Accepted with PLAN-0006 on 2026-12-16. Milestone acceptance is separate.
