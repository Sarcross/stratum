# M3 informational dialog validation

Use this procedure for [PLAN-0004](../../docs/plans/0004-shared-ui-library.md)
VAL-004. It exercises the [UI library](../../lib/ui.sh) without bootstrap,
a release archive or M4.

## Prepare the guest

1. Confirm the target is a disposable Lubuntu VM. Take a snapshot.
   Use an ordinary account in a foreground terminal with Bash and Whiptail
   already available. Stop and record a blocker if either is missing.
2. From the trusted project root, record the revision and any local changes
   under test, guest release, terminal application and the following output.
   Use a fresh shell so interruption cannot affect an existing session.

```bash
bash --noprofile --norc
printf 'Bash %s, TERM %s\n' "$BASH_VERSION" "$TERM"
whiptail --version
stty size
stty -g
source ./lib/ui.sh || exit 1
```

Record the initial terminal settings for comparison. Keep standard input
and output attached to the same terminal. Run this block once per case.
The conditional captures the original function status without a pipeline.

```bash
if ui_message '--help' $'--yesno "quoted" * $HOME\nSecond line'; then
    result=0
else
    result=$?
fi
printf 'ui_message returned %s\n' "$result"
stty -g
```

## Cases

| Action | Expected observation |
|---|---|
| Inspect the normal-size dialog and press Enter on OK. | One focused OK button, literal title and two lines of text. No help screen, substitution or yes/no prompt. Return 0. |
| Repeat and press Escape. | Dialog closes with 1. No retry or assertion that the user cancelled. |
| Repeat and interrupt with Ctrl+C. | Record whether the caller survives and whether it resumes the conditional. Expect 1 when the interrupted dialog returns control normally. A terminated shell has no function result. |
| Reduce the terminal size, record `stty size` and repeat. | Verify readable content and 0 on acknowledgement if it fits. For a reported display failure expect 1 and available diagnostics. Record clipping, hangs or false success as findings. |

After each case check the prompt, keyboard input, echo and terminal settings.
Restore the original size and repeat the OK case to verify recovery. If the
shell exits, start a fresh one and record the interruption separately.
If the terminal is unusable, stop the case and recover from the snapshot.

## Evidence

Record the date, environment, dimensions, actions, actual results, return
values, recovery and limitations in PLAN-0004 §14. Sanitize any diagnostic
output. Restore the snapshot after preserving the evidence.
