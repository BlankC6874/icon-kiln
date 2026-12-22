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
for key in CFBundleShortVersionString CFBundleVersion LSMinimumSystemVersion CFBundleIdentifier CFBundleIconFile; do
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
plist="$app/Contents/Info.plist"
project=io.github.blankc6874.iconkiln.project
test "$(plutil -extract CFBundleDocumentTypes.0.CFBundleTypeRole raw "$plist")" = Editor
test "$(plutil -extract CFBundleDocumentTypes.0.LSHandlerRank raw "$plist")" = Owner
test "$(plutil -extract CFBundleDocumentTypes.0.LSItemContentTypes.0 raw "$plist")" = "$project"
test "$(plutil -extract UTExportedTypeDeclarations.0.UTTypeIdentifier raw "$plist")" = "$project"
test "$(/usr/libexec/PlistBuddy -c 'Print UTExportedTypeDeclarations:0:UTTypeTagSpecification:public.filename-extension:0' "$plist")" = iconkiln
# The system composes the document from the application icon and filename extension.
for key in CFBundleDocumentTypes.0.CFBundleTypeIconFile UTExportedTypeDeclarations.0.{UTTypeIconFile,UTTypeIconFiles,UTTypeIcons}; do
  if plutil -extract "$key" xml1 -o - "$plist" >/dev/null 2>&1; then
    echo "Unexpected document icon override: $key" >&2
    exit 1
  fi
done
test ! -e "$app/Contents/Resources/IconKilnProject.icns"
iconset="$scratch/AppIcon.iconset"
iconutil -c iconset "$app/Contents/Resources/AppIcon.icns" -o "$iconset"
for edge in 16 32 128 256 512; do
  for scale in 1 2; do
    suffix=""
    if [[ "$scale" == 2 ]]; then suffix="@2x"; fi
    pixels=$((edge * scale))
    dimensions=$(sips -g pixelWidth -g pixelHeight "$iconset/icon_${edge}x${edge}${suffix}.png" | awk '/pixel(Width|Height):/ {print $2}')
    [[ "$dimensions" == "$pixels"$'\n'"$pixels" ]]
  done
done
sdk=$(xcrun vtool -show-build "$bin" | awk '$1 == "sdk" {print $2}')
if (( ${sdk%%.*} >= 27 )); then
  test "$(/usr/libexec/PlistBuddy -c 'Print CFBundleIconName' "$app/Contents/Info.plist")" = AppIcon
  xcrun assetutil --info "$app/Contents/Resources/Assets.car" > "$scratch/assets.json"
  python3 - "$scratch/assets.json" <<'PY'
import json
import sys

with open(sys.argv[1]) as catalog:
    appearances = {asset.get("Appearance") for asset in json.load(catalog)
                   if asset.get("AssetType") == "IconImageStack" and asset.get("Name") == "AppIcon"}
expected = {"NSAppearanceNameAqua", "NSAppearanceNameDarkAqua", "ISAppearanceTintable"}
if not expected.issubset(appearances):
    sys.exit("Missing layered AppIcon appearances: " + str(expected - appearances))
PY
fi
echo "Verified package metadata, $arch executable, signature, license, notices, Finder association, system document icon configuration and app icon."
