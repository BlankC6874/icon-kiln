#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
swift build -c release --product IconKiln
bin=$(swift build -c release --show-bin-path)
out=dist/macos
app="$out/Icon Kiln.app"
mkdir -p "$app/Contents/MacOS" "$app/Contents/Resources"
cp "$bin/IconKiln" "$app/Contents/MacOS/"
cp macos/Info.plist "$app/Contents/"
scratch=$(mktemp -d)
trap 'rm -rf "$scratch"' EXIT
iconset="$scratch/AppIcon.iconset"
mkdir "$iconset"
for edge in 16 32 128 256 512; do
  for scale in 1 2; do
    suffix=""
    if [[ "$scale" == 2 ]]; then suffix="@2x"; fi
    pixels=$((edge * scale))
    sips -z "$pixels" "$pixels" experiments/apple-icon/samples/logo.png \
      --out "$iconset/icon_${edge}x${edge}${suffix}.png" > /dev/null
  done
done
iconutil -c icns "$iconset" -o "$app/Contents/Resources/AppIcon.icns"
codesign --force --sign - "$app"
codesign --verify --strict "$app"
zip="$out/icon-kiln-macos-$(uname -m).zip"
ditto -c -k --keepParent "$app" "$zip"
shasum -a 256 "$zip"
