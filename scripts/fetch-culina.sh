#!/bin/sh
# Download the culina release that .culina-version pins, check its
# SHA-256, and unpack it into .culina-bin/ (the binaries and css/).
# A dot directory, so culina-site does not read it as part of the
# collection. Use it as CULINA_BIN for scripts/build-site.sh.
set -eu

pin=.culina-version
tag=$(awk '$1 == "tag" { print $2 }' "$pin")
sha=$(awk '$1 == "sha256" { print $2 }' "$pin")
case "$tag" in v[0-9]*.[0-9]*.[0-9]*) ;; *) echo "$0: $pin: bad tag '$tag'" >&2; exit 1 ;; esac
case "$sha" in *[!0-9a-f]* | "") echo "$0: $pin: bad sha256" >&2; exit 1 ;; esac
[ ${#sha} -eq 64 ] || { echo "$0: $pin: sha256 is not 64 hex digits" >&2; exit 1; }

name="culina-$tag-x86_64-linux-musl.tar.gz"
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
curl -fsSL -o "$tmp/$name" "https://github.com/kitlaan/culina/releases/download/$tag/$name"
echo "$sha  $tmp/$name" | sha256sum -c -

rm -rf .culina-bin
mkdir .culina-bin
tar -xzf "$tmp/$name" -C .culina-bin --strip-components=1
.culina-bin/culina-site --version
