#!/bin/sh
set -eu

root="$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)"
cd "$root"

version=v4.3.5
os="$(uname -s)"
arch="$(uname -m)"

case "$os/$arch" in
    Darwin/arm64)
        asset=tailwindcss-macos-arm64
        checksum=f3f4f5d1727e2b693b8f1c9a1492b5dd87008c86ea286bee1589cb458e6235fc
        ;;
    Darwin/x86_64)
        asset=tailwindcss-macos-x64
        checksum=a63702686a3ed048b3135d84a73be49ea9d47f880c9b20e54b3ef60934ad8cdf
        ;;
    Linux/aarch64 | Linux/arm64)
        asset=tailwindcss-linux-arm64
        checksum=ffcd0d21dbd7c605dc12743ff0c0b47debc963c86b399674084c1c8f2c96ecad
        ;;
    Linux/x86_64)
        asset=tailwindcss-linux-x64
        checksum=e47695cee3f0d90623a91f3939b08bdee610eb5ad99340adff9d4145b284d6cc
        ;;
    *)
        printf 'Unsupported Tailwind CLI platform: %s/%s\n' "$os" "$arch" >&2
        exit 1
        ;;
esac

cache="storage/framework/tailwindcss"
binary="$cache/$asset"
download="$binary.tmp.$$"

if [ ! -x "$binary" ]; then
    mkdir -p "$cache"
    trap 'rm -f "$download"' EXIT HUP INT TERM
    curl -fsSL "https://github.com/tailwindlabs/tailwindcss/releases/download/$version/$asset" -o "$download"
    if command -v shasum >/dev/null 2>&1; then
        actual="$(shasum -a 256 "$download" | awk '{print $1}')"
    else
        actual="$(sha256sum "$download" | awk '{print $1}')"
    fi
    if [ "$actual" != "$checksum" ]; then
        printf 'Tailwind CLI checksum mismatch for %s\n' "$asset" >&2
        exit 1
    fi
    mv "$download" "$binary"
    chmod +x "$binary"
    trap - EXIT HUP INT TERM
fi

"$binary" --input resources/css/app.css --output public/app.css "$@"
