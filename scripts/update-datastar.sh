#!/bin/sh
set -eu

if [ "$#" -ne 1 ] || ! printf '%s\n' "$1" | grep -Eq '^v[0-9]+\.[0-9]+\.[0-9]+$'; then
    printf 'Usage: %s vMAJOR.MINOR.PATCH\n' "$0" >&2
    exit 2
fi

version=$1
root="$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)"
cd "$root"

directory=public/vendor
bundle="$directory/datastar.js"
license="$directory/LICENSE.datastar.md"
version_file="$directory/datastar.version"
bundle_tmp="$bundle.tmp.$$"
license_tmp="$license.tmp.$$"
version_tmp="$version_file.tmp.$$"

mkdir -p "$directory"
trap 'rm -f "$bundle_tmp" "$license_tmp" "$version_tmp"' 0 HUP INT TERM

curl -fsSL "https://raw.githubusercontent.com/starfederation/datastar/$version/bundles/datastar.js" -o "$bundle_tmp"
curl -fsSL "https://raw.githubusercontent.com/starfederation/datastar/$version/LICENSE.md" -o "$license_tmp"

if ! grep -Fqx "// Datastar $version" "$bundle_tmp"; then
    printf 'The Datastar bundle for %s did not match its release tag.\n' "$version" >&2
    exit 1
fi
if ! grep -Fq 'Star Federation' "$license_tmp"; then
    printf 'The Datastar license for %s did not contain its copyright notice.\n' "$version" >&2
    exit 1
fi

printf '%s\n' "$version" > "$version_tmp"
mv "$bundle_tmp" "$bundle"
mv "$license_tmp" "$license"
mv "$version_tmp" "$version_file"
