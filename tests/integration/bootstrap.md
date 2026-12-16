# Combined bootstrap and welcome dialog validation

## Prepare the first release

The maintainer reported that the refactored bootstrap reached the download
on Lubuntu and stopped at HTTP 404. GitHub had no published release on
2026-12-16. The welcome dialog was not reached.

The local candidate at `dist/v0.1.0/stratum.tar.gz` came from `7f0ad60`.
Its SHA-256 is `c5172e909a336fce86e0655808f859e15615d6bde27d40264e5354e1c07de556`.
The three runtime files matched the checkout byte for byte and setup.sh
was executable. A temporary copy of the isolated bootstrap test used this
archive in both framework cases. OK returned 0 and Escape returned 1.
Workspace cleanup, the setup suite and the UI suite passed.

1. Merge the reviewed feature branch. Reference [issue #9](https://github.com/Sarcross/stratum/issues/9)
   without auto-closing it before the interactive guest check.
2. From the intended release commit on main, run the following in the
   repository root. The directory must be new. The explicit file list
   keeps development files out and places setup.sh at the archive root.

```sh
(
    set -eu
    revision=$(git rev-parse HEAD)
    output=dist/v0.1.0-$revision
    mkdir -p dist
    mkdir "$output"
    git show "$revision:VERSION" >"$output/version.txt"
    printf '0.1.0\n' | cmp - "$output/version.txt"
    git -c tar.umask=0022 archive --format=tar.gz \
        --output="$output/stratum.tar.gz" "$revision" VERSION setup.sh lib/ui.sh
    cd "$output"
    gzip -t stratum.tar.gz
    tar -tzvf stratum.tar.gz
    sha256sum stratum.tar.gz >stratum.tar.gz.sha256
)
```

3. Confirm the layout and executable bit. Compare the runtime files with
   the tested candidate. A merge can change archive metadata and its hash.
   Retest changed files before publication.
4. With maintainer authorization, tag that commit `v0.1.0` and publish a
   stable GitHub Release marked latest. Attach **stratum.tar.gz** explicitly.
   GitHub's generated source archive has a wrapper directory. Keep bootstrap.sh
   separate for the initial invocation. No permanent framework install is
   expected. Bootstrap extracts, runs the welcome dialog and removes its workspace.
5. From the output directory, verify the public endpoint against the local package.

```sh
curl -q -fSL --proto '=https' --proto-redir '=https' \
    -o downloaded.tar.gz https://github.com/Sarcross/stratum/releases/latest/download/stratum.tar.gz &&
    cmp stratum.tar.gz downloaded.tar.gz
```

## Remaining M2 checks

Use one separately authorized disposable Lubuntu snapshot for M2 and M4.
Never provision WSL. Record revision, guest details and observed results
in the follow-up record below. Close issue #9 after interactive M4 verification and integration. Obtain maintainer acceptance before closing M2, M4 and the release.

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

Record the final tag, commit, asset digest, public download comparison and guest observations here.

Historical evidence before PLAN-0006 follows.

| Criteria | Result | Evidence or reason |
|---|---|---|
| PLAN-0003 VAL-005 | Passed | 2026-12-13, Lubuntu VM. The maintainer confirmed expected bootstrapper behaviour after refactoring. Branch head at report time was `70e40a9`. |
| AC-002–004, AC-007, AC-009 | Not Run | Outstanding comparisons and live status checks only. Prior results are recorded in PLAN-0002 §14. |
| AC-010 | Blocked | M4 and the published archive are required. |

Milestone acceptance remains pending.
