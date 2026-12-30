#!/usr/bin/env bash
# Run after writing the Release header; input is the distribution directory.
set -euo pipefail
cd "${1:?distribution directory required}"
[[ -d main ]]
for algorithm in md5sum sha1sum sha256sum; do
    case "$algorithm" in md5sum) title=MD5Sum;; sha1sum) title=SHA1;; sha256sum) title=SHA256;; esac
    printf '%s:\n' "$title"
    while IFS= read -r -d '' path; do
        checksum=$("$algorithm" -- "$path")
        # Paths produced by the APT repo generator are ordinary names.
        # Strip the filename from coreutils output; reject escaped filename hashes.
        hash=${checksum%% *}
        [[ "$hash" =~ ^[0-9a-f]+$ ]]
        bytes=$(stat -c%s -- "$path")
        printf ' %s %s %s\n' "$hash" "$bytes" "$path"
    done < <(find main -type f -print0 | sort -z)
done
