---
name: stratum-package-release
description: Build and verify the next local Stratum release archive and checksum from a committed revision, or supply runnable packaging commands when execution is unavailable.
---

Follow [AGENTS.md](../../../AGENTS.md) and [release management](../../../CONTRIBUTING.md#14-release-management). Package locally only. Leave version edits, Git changes, tagging, uploads and publication to the maintainer. Never run provisioning.

Use the requested commit or default to the intended local `main` tip. Inspect branch, status and available tags. Report excluded working changes and any known divergence from the intended release. Read `VERSION` from that commit. Never guess a version bump. If the requested version disagrees, the version is already tagged at another commit or the source is unclear, explain the conflict before packaging.

Check the [release procedure](../../../tests/integration/bootstrap.md#prepare-the-first-release) and [bootstrap layout](../../../docs/contracts/bootstrap.md#85-file-and-directory-interfaces). Review the selected framework's runtime dependencies. Adapt the explicit file list as the framework grows. Exclude bootstrap.sh, development files and wrapper directories.

Run the following from the repository root with the selected revision pinned in place of `main`. If execution is unavailable, denied or fails, briefly explain why and **print the complete, adapted commands** in one copyable shell block. Use `main` if inspection is unavailable. Include any prerequisite fixes separately. Keep failing validation checks intact and distinguish unrun steps from successful ones.

```sh
(
    set -eu
    revision=$(git rev-parse --verify 'main^{commit}')
    version=$(git show "$revision:VERSION")
    case "$version" in '' | *[!0-9.]*) echo "Invalid VERSION" >&2; exit 1 ;; esac
    printf '%s\n' "$version" | grep -Eq '^[0-9]+\.[0-9]+\.[0-9]+$'
    mkdir -p dist
    output=$(mktemp -d "dist/v$version-$revision.XXXXXX")
    git show "$revision:VERSION" >"$output/version.txt"
    printf '%s' "$version" | cmp -s - "$output/version.txt" ||
        printf '%s\n' "$version" | cmp - "$output/version.txt"

    git -c tar.umask=0022 archive --format=tar.gz \
        --output="$output/stratum.tar.gz" "$revision" VERSION setup.sh lib/ui.sh
    printf 'Release v%s from %s in %s\n' "$version" "$revision" "$output"
    cd "$output"
    gzip -t stratum.tar.gz
    tar -tzvf stratum.tar.gz
    sha256sum stratum.tar.gz >stratum.tar.gz.sha256
    sha256sum -c stratum.tar.gz.sha256
    cat stratum.tar.gz.sha256
)
```

Check the listing for exactly the intended regular files and directories, including executable root-level `setup.sh`, `VERSION` and `lib/ui.sh`. Explain this check when handing off commands. On success report the tag, commit, archive and checksum paths, digest and validation results. Only `stratum.tar.gz` and its optional checksum are release assets. Apply the [next skill guidance](../../../docs/workflows/agentic-development.md#next-skill).
