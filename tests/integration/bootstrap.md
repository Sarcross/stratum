# Combined bootstrap and welcome dialog validation

## Remaining M2 checks

Use one separately authorized disposable Lubuntu snapshot for M2 and M4.
Never provision WSL. Record revision, guest details and observed results
in [PLAN-0006 §14](../../docs/plans/0006-simplified-bootstrap-and-setup.md#14-validation-evidence).

1. Require authorization for the guest, network, sudo and persistent package
   changes. Use a standard account. Record existing sources, installed tools,
   APT-Fast configuration, terminal settings (stty -g) and temporary resources.
2. Run sh /path/to/bootstrap.sh outside the checkout. Check authentication,
   background refresh, missing packages, APT-Fast reuse or verified installation,
   and eligible VirtualBox tools. Preserve manual Oracle installations.
3. Verify latest release retrieval, version and one welcome dialog. OK returns
   zero. If no published asset exists, record the blocked handoff and verify
   the 404 diagnostic and cleanup. Do not publish as part of this test.
4. Repeat with Escape and Ctrl+C during display. Expect nonzero, usable
   keyboard echo, unchanged terminal settings and no surviving helper or
   workspace. Avoid interrupting package writes. Signals sent only to the
   parent may wait for the foreground process.
5. Retry normally. Check preserved package sources and APT-Fast settings,
   no redundant installs and successful cleanup. Record limitations and
   restore the authorized snapshot.

## Follow-up record

Historical evidence before PLAN-0006 follows.

| Criteria | Result | Evidence or reason |
|---|---|---|
| PLAN-0003 VAL-005 | Passed | 2026-12-13, Lubuntu VM. The maintainer confirmed expected bootstrapper behaviour after refactoring. Branch head at report time was `70e40a9`. |
| AC-002–004, AC-007, AC-009 | Not Run | Outstanding comparisons and live status checks only. Prior results are recorded in PLAN-0002 §14. |
| AC-010 | Blocked | M4 and the published archive are required. |

Milestone acceptance remains pending.
