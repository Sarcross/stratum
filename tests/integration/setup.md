# M4 welcome dialog on disposable Lubuntu

Use this procedure for [PLAN-0005](../../docs/plans/0005-provisioning-orchestrator.md)
VAL-005 after independent review. It runs only the extracted framework.
The [M2 live handoff](bootstrap.md#remaining-m2-checks) requires a separately
authorized release and provisioning run.

## Prepare

1. Snapshot a disposable Lubuntu guest. Use an ordinary account in a
   foreground terminal with Bash, cmp, stty, Whiptail and Linux procfs available.
   Record a blocker if prerequisites are missing.
2. Copy the reviewed executable `setup.sh`, `VERSION` and `lib/ui.sh` into
   a fresh trusted directory preserving modes and paths. Record the revision
   and any local changes. Change into that directory and start a fresh
   interactive Bash session. Keep standard input and output on that terminal.
3. Record the guest release, terminal application and the following baseline.

```bash
bash --version
whiptail --version
printf 'TERM=%s\n' "$TERM"
stty size
before=$(stty -g)
cat VERSION
```

## Exercise the dialog

Repeat this block for each case. The subshell prints its own PID and then
replaces itself with the framework so the PID remains valid during display.

```bash
(printf 'setup PID %s\n' "$BASHPID" >&2; exec ./setup.sh)
result=$?
printf 'setup status %s\n' "$result"
[[ $(stty -g) == "$before" ]] || printf 'Terminal settings changed\n'
```

| Action | Expected observation |
|---|---|
| Read the diagnostic and press Enter on OK | One welcome identifies Stratum and matches the version file. Status 0. |
| Press Escape | Status 1 with no acknowledgement. No claim of deliberate cancellation. |
| Press Ctrl+C during display | Status 130 when M4 receives INT. Record signal delivery and any unexpected outcome. |
| From another guest terminal, send `kill -TERM PID` only to the displayed setup PID | Dialog closes without another keystroke. Status 143. |
| Repeat the directed test with `kill -HUP PID` and `kill -INT PID` on fresh runs | Status 129 and 130 respectively. |

Substitute the current numeric PID only after verifying the process belongs
to this run. Check keyboard echo, prompt, terminal settings and absence of
surviving framework or dialog processes after each case. Repeat OK after
failures. Record any rendering or terminal restoration problem before
recovery. No follow-up provisioning or extra dialogs should occur.

## Evidence

Record date, revision, guest details, commands, observed statuses, terminal
comparisons, limitations and sanitized evidence in PLAN-0005 §14. Restore
the snapshot under the authorized test procedure. These checks do not
establish successful retrieval of a published release.
