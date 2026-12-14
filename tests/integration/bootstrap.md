# M2 disposable Lubuntu validation

The maintainer accepted [PLAN-0002](../../docs/plans/0002-bootstrapper.md)
on 2026-12-13. This procedure tracks the remaining release and VM evidence
required for M2. Use the existing results in PLAN-0002 §14 as the baseline.

## Remaining M2 checks

- [ ] **AC-002 and AC-009** — Capture sudo denial and refresh behaviour.
  Compare helper processes and private workspaces before and after success,
  failure and cancellation. Check that no run-owned resources remain.
- [ ] **AC-003 and AC-004** — Compare APT sources, native tools, package
  state and APT-Fast configuration before and after a retry. Confirm no
  duplicate settings or unintended changes. The prior audit reported no issues.
- [ ] **AC-007 and AC-009** — Capture the status immediately after a
  controlled Ctrl+C during retrieval using `echo "$?"`. Expect 130 before
  launch. After launch compare the observed child and parent statuses.
  Verify the terminal remains usable. Avoid interrupting dpkg writes.
- [ ] **AC-010** — With the M4 entry point and authorized published asset,
  verify the actual latest download, extraction, interactive welcome dialog,
  cancellation, cleanup and exit status.
- [ ] Record evidence below and obtain explicit M2 acceptance.

Track intermittent resizing separately. If reproduced, record the host
VirtualBox version, guest display controller and desktop session. Clipboard
and file exchange already passed. Running VMSVGA clients alone do not
establish that the screen resizes.

## Procedure

Never provision the development host. Obtain maintainer authorization for
the named disposable VM and its package, network and system changes.
Review the [pinned APT-Fast source](../../docs/plans/0002-bootstrapper.md#92-external-dependencies)
before privileged use. Resolve blocking review findings first.

1. Snapshot a clean Lubuntu guest. Record its release, architecture, shell,
   sudo policy, tool versions, package sources and existing configuration.
   Use a standard account in an interactive terminal. Copy only the reviewed
   bootstrap script into the guest. Keep private data out of logs.
2. From another directory run `sh /path/to/bootstrap.sh`. First cancel
   authentication. Verify nonzero status, no package changes, no surviving
   refresh helper and no remaining run directory. Repeat with valid access.
3. Verify initial authentication remains interactive and package installs
   proceed without confirmation. On Ubuntu VirtualBox check both guest
   utilities and Whiptail before release retrieval. Reboot if needed and
   test clipboard text and a non-sensitive file with host sharing enabled.
   Check that a missing release leaves installed utilities available.
   Observe native authenticated package operations and targeted sudo calls.
   Check that no new source or key appears. Compare installed APT-Fast bytes
   with §9.2, verify root ownership and protected modes, and inspect both
   possible configuration locations. Observe apt-get and aria2c acquisition
   for missing Whiptail. Confirm that download checks remain enabled and no
   shared lock, credential or download list is exposed. Stop on uncertainty.
4. Exercise failures using independent snapshots. Include unavailable network,
   existing conflicting configuration and cancellation during retrieval.
   Avoid interrupting live dpkg writes. Check diagnostics, status and surviving
   processes and files. Retry after correcting the cause. Verify compatible
   settings survive, unrelated files remain intact and entries are not duplicated.
5. For AC-010 require the actual published latest asset with root-level
   executable `setup.sh` and readable `VERSION`. Confirm the M4 welcome
   dialog has terminal input as the standard user. Exercise normal completion,
   cancellation and supported signals. Compare observed child and parent
   statuses. Check cleanup separately even on success. If no release exists,
   record this check as blocked.
6. Record commands, target identity, package versions, release version,
   results, limitations and sanitized evidence in the follow-up record below. Restore
   the guest snapshot under the authorized test procedure.

## Follow-up record

Use the [testing result classifications](../../docs/testing.md#17-validation-evidence).
Include the date, revision, target, commands, observations and any limitations.

| Criteria | Result | Evidence or reason |
|---|---|---|
| PLAN-0003 VAL-005 | Passed | 2026-12-13, Lubuntu VM. The maintainer confirmed expected bootstrapper behaviour after refactoring. Branch head at report time was `70e40a9`. |
| AC-002–004, AC-007, AC-009 | Not Run | Outstanding comparisons and live status checks only. Prior results are recorded in PLAN-0002 §14. |
| AC-010 | Blocked | M4 and the published archive are required. |

Milestone acceptance remains pending.
