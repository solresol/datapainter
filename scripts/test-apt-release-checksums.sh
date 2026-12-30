#!/usr/bin/env bash
set -euo pipefail
here=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
tmp=$(mktemp -d);trap 'rm -rf "$tmp"' EXIT
root="$tmp/dists/stable"
mkdir -p "$root/main/binary-amd64"
printf 'Package: fixture\nVersion: 1\n' > "$root/main/binary-amd64/Packages"
gzip -n -c "$root/main/binary-amd64/Packages" > "$root/main/binary-amd64/Packages.gz"
printf 'Origin: Fixture\n' > "$root/Release"
"$here/apt-release-checksums.sh" "$root" >> "$root/Release"
python3 - "$root" <<'PY'
import hashlib,sys
from pathlib import Path
root=Path(sys.argv[1])
algo=None
seen=set()
for row in (root/'Release').read_text().splitlines():
    if row in ('MD5Sum:','SHA1:','SHA256:'):
        algo={'MD5Sum:':'md5','SHA1:':'sha1','SHA256:':'sha256'}[row]
    elif algo:
        digest,n,path=row.split(maxsplit=2)
        data=(root/path).read_bytes()
        assert len(data)==int(n) and hashlib.new(algo,data).hexdigest()==digest
        seen.add((algo,path))
assert len(seen)==6
PY
printf 'Release checksum regression passed\n'
