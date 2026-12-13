# M2 disposable Lubuntu validation

Full validation remains pending. PLAN-0002 records partial VM observations. Never provision the development host.
Obtain maintainer authorization for the named disposable VM and its package,
network and system changes. Review the pinned [APT-Fast source and configuration
policy](../../docs/plans/0002-bootstrapper.md#92-external-dependencies) before
privileged use. Resolve blocking review findings first.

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
   results, limitations and sanitized evidence in PLAN-0002 §14. Restore
   the guest snapshot under the authorized test procedure.
