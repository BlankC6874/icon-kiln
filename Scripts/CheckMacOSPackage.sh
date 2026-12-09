#!/bin/bash
set -euo pipefail
dir=${1:-dist/macos}
arch=${2:-$(uname -m)}
zip="icon-kiln-macos-$arch.zip"
repo=$(cd "$(dirname "$0")/.." && pwd)
(cd "$dir" && shasum -a 256 -c "$zip.sha256")
scratch=$(mktemp -d)
trap 'rm -rf "$scratch"' EXIT
ditto -x -k "$dir/$zip" "$scratch"
app="$scratch/Icon Kiln.app"
bin="$app/Contents/MacOS/IconKiln"
codesign --verify --deep --strict "$app"
test "$(lipo -archs "$bin")" = "$arch"
for key in CFBundleShortVersionString CFBundleVersion LSMinimumSystemVersion CFBundleIdentifier; do
  test "$(/usr/libexec/PlistBuddy -c "Print $key" "$app/Contents/Info.plist")" = \
    "$(/usr/libexec/PlistBuddy -c "Print $key" "$repo/macos/Info.plist")"
done
for language in zh-Hans en; do
  strings="$language.lproj/Localizable.strings"
  cmp "$repo/Sources/IconKilnCore/Resources/$strings" "$app/Contents/Resources/$strings"
  plutil -lint "$app/Contents/Resources/$strings"
done
cmp "$repo/LICENSE" "$app/Contents/Resources/LICENSE"
cmp "$repo/NOTICE.md" "$app/Contents/Resources/NOTICE.md"
test -s "$app/Contents/Resources/AppIcon.icns"
echo "Verified package metadata, $arch executable, signature, license, notices and icon."
