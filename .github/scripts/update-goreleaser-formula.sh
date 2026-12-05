#!/bin/bash
# Points a formula with per-platform release builds made by GoReleaser
# (<project>_<version>_<os>_<arch>.tar.gz, with <project>_<version>_checksums.txt)
# at the latest (non-prerelease) GitHub release of its project. Every
# archive's checksum is taken from the release's checksums file and checked
# against the download. Prints the new version, or nothing if the formula is
# current.
#
# Usage: .github/scripts/update-goreleaser-formula.sh <formula-file> <owner/repo> <project> [version]
# Written for bash 3.2 (macOS runners).
set -euo pipefail

FORMULA="${1:?usage: $0 <formula-file> <owner/repo> <project> [version]}"
REPO="${2:?usage: $0 <formula-file> <owner/repo> <project> [version]}"
PROJECT="${3:?usage: $0 <formula-file> <owner/repo> <project> [version]}"

version="${4:-}"
if [ -z "$version" ]; then
    tag="$(gh release view --repo "$REPO" --json tagName --jq .tagName)"
    version="${tag#v}"
fi
[[ "$version" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]] || { echo "error: '$version' is not a release version" >&2; exit 1; }

current="$(sed -n "s|.*/releases/download/v\([^/]*\)/.*|\1|p" "$FORMULA" | head -1)"
if [ "$current" = "$version" ] && ! grep -q 'sha256 "0\{64\}"' "$FORMULA"; then
    echo "$PROJECT is current ($version)" >&2
    exit 0
fi

base="https://github.com/$REPO/releases/download/v$version"
checksums="$(curl -fsSL "$base/${PROJECT}_${version}_checksums.txt")"
shas="$(mktemp)"
trap 'rm -f "$shas"' EXIT
for platform in $(sed -n 's|.*_\([a-z]*_[a-z0-9]*\)\.tar\.gz".*|\1|p' "$FORMULA"); do
    asset="${PROJECT}_${version}_${platform}.tar.gz"
    sha="$(printf '%s\n' "$checksums" | awk -v f="$asset" '$2 == f { print $1 }')"
    [[ "$sha" =~ ^[0-9a-f]{64}$ ]] || { echo "error: no checksum for $asset" >&2; exit 1; }
    # Don't trust the published checksum blindly: it must match the archive.
    actual="$(curl -fsSL "$base/$asset" | shasum -a 256 | cut -d' ' -f1)"
    [ "$actual" = "$sha" ] || { echo "error: $asset is $actual, release says $sha" >&2; exit 1; }
    echo "$platform $sha" >> "$shas"
done
[ -s "$shas" ] || { echo "error: no platform URLs in $FORMULA" >&2; exit 1; }

# Each url line names its platform; the sha256 line after it gets that
# platform's checksum.
awk -v base="$base" -v project="$PROJECT" -v version="$version" '
    FNR == NR { sha[$1] = $2; next }
    /^ *url "/ && match($0, /_[a-z]+_[a-z0-9]+\.tar\.gz"/) {
        platform = substr($0, RSTART + 1, RLENGTH - 9)
        indent = substr($0, 1, index($0, "url") - 1)
        print indent "url \"" base "/" project "_" version "_" platform ".tar.gz\""
        next
    }
    /^ *sha256 "/ && platform != "" {
        indent = substr($0, 1, index($0, "sha256") - 1)
        print indent "sha256 \"" sha[platform] "\""
        platform = ""
        next
    }
    { print }
' "$shas" "$FORMULA" > "$FORMULA.new"
mv "$FORMULA.new" "$FORMULA"
echo "$PROJECT: ${current:-none} -> $version" >&2
echo "$version"
