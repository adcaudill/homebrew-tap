#!/bin/bash
# Points a formula at the latest (non-prerelease) GitHub release of its
# project. Prints the new version, or nothing if the formula is current.
#
# Usage: .github/scripts/update-formula.sh <formula-file> <owner/repo> [version]
# The release must have <name>-<version>-macos.tar.gz and a matching .sha256.
set -euo pipefail

FORMULA="${1:?usage: $0 <formula-file> <owner/repo> [version]}"
REPO="${2:?usage: $0 <formula-file> <owner/repo> [version]}"
NAME="${REPO#*/}"

version="${3:-}"
if [ -z "$version" ]; then
    tag="$(gh release view --repo "$REPO" --json tagName --jq .tagName)"
    version="${tag#v}"
fi
[[ "$version" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]] || { echo "error: '$version' is not a release version" >&2; exit 1; }

current="$(sed -n "s|.*/releases/download/v\([^/]*\)/.*|\1|p" "$FORMULA")"
if [ "$current" = "$version" ] && ! grep -q 'sha256 "0\{64\}"' "$FORMULA"; then
    echo "$NAME is current ($version)" >&2
    exit 0
fi

asset="$NAME-$version-macos.tar.gz"
url="https://github.com/$REPO/releases/download/v$version/$asset"
sha="$(curl -fsSL "$url.sha256" | awk -v f="$asset" '$2 == f { print $1 }')"
[[ "$sha" =~ ^[0-9a-f]{64}$ ]] || { echo "error: no checksum for $asset in $url.sha256" >&2; exit 1; }
# Don't trust the published checksum blindly: it must match the tarball.
actual="$(curl -fsSL "$url" | shasum -a 256 | cut -d' ' -f1)"
[ "$actual" = "$sha" ] || { echo "error: $asset is $actual, release says $sha" >&2; exit 1; }

sed -i.bak -e "s|^  url \".*\"|  url \"$url\"|" -e "s|^  sha256 \".*\"|  sha256 \"$sha\"|" "$FORMULA"
rm -f "$FORMULA.bak"
echo "$NAME: ${current:-none} -> $version" >&2
echo "$version"
