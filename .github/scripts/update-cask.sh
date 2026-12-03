#!/bin/bash
# Points a cask at the latest (non-prerelease) GitHub release of its project.
# Prints the new version, or nothing if the cask is current.
#
# Usage: .github/scripts/update-cask.sh <cask-file> <owner/repo> <team-id> [version]
# The release must have <name>-<version>-arm64.dmg and <name>-<version>-x64.dmg.
#
# These releases publish no usable DMG checksums (latest-mac.yml hashes the
# DMGs before their notarization ticket is stapled), so the checksums are
# computed here, and each DMG must instead be notarized and contain an app
# signed with the project's Developer ID (<team-id>). Runs on macOS only.
set -euo pipefail

usage="usage: $0 <cask-file> <owner/repo> <team-id> [version]"
CASK="${1:?$usage}"
REPO="${2:?$usage}"
TEAM="${3:?$usage}"
NAME="${REPO#*/}"

version="${4:-}"
if [ -z "$version" ]; then
    tag="$(gh release view --repo "$REPO" --json tagName --jq .tagName)"
    version="${tag#v}"
fi
[[ "$version" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]] || { echo "error: '$version' is not a release version" >&2; exit 1; }

current="$(sed -n 's|^  version "\(.*\)"$|\1|p' "$CASK")"
if [ "$current" = "$version" ] && ! grep -q '"0\{64\}"' "$CASK"; then
    echo "$NAME is current ($version)" >&2
    exit 0
fi

work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT

# Prints the DMG's sha256 after checking its notarization and the app's signature.
check_dmg() {
    local dmg="$1" mnt app
    xcrun stapler validate -q "$dmg" || { echo "error: $(basename "$dmg") has no stapled notarization ticket" >&2; return 1; }
    mnt="$work/mnt"
    hdiutil attach -quiet -nobrowse -readonly -mountpoint "$mnt" "$dmg"
    app="$(find "$mnt" -maxdepth 1 -name '*.app' | head -1)"
    if [ -z "$app" ] \
        || ! codesign --verify --deep --strict "$app" \
        || [ "$(codesign -dv "$app" 2>&1 | sed -n 's/^TeamIdentifier=//p')" != "$TEAM" ] \
        || ! spctl --assess --type execute "$app" 2>/dev/null; then
        hdiutil detach -quiet "$mnt"
        echo "error: $(basename "$dmg") doesn't hold an app signed by team $TEAM and accepted by Gatekeeper" >&2
        return 1
    fi
    hdiutil detach -quiet "$mnt"
    shasum -a 256 "$dmg" | cut -d' ' -f1
}

for arch in arm64 x64; do
    asset="$NAME-$version-$arch.dmg"
    curl -fsSL -o "$work/$asset" "https://github.com/$REPO/releases/download/v$version/$asset"
    sha="$(check_dmg "$work/$asset")"
    declare "sha_$arch=$sha"
    rm -f "$work/$asset"
done

sed -i.bak \
    -e "s|^  version \".*\"|  version \"$version\"|" \
    -e "s|arm:   \"[0-9a-f]\{64\}\"|arm:   \"$sha_arm64\"|" \
    -e "s|intel: \"[0-9a-f]\{64\}\"|intel: \"$sha_x64\"|" \
    "$CASK"
rm -f "$CASK.bak"
grep -q "\"$sha_arm64\"" "$CASK" && grep -q "\"$sha_x64\"" "$CASK" || { echo "error: couldn't update checksums in $CASK" >&2; exit 1; }
echo "$NAME: ${current:-none} -> $version" >&2
echo "$version"
