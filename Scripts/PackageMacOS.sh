#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
# AppKit selects its toolbar appearance using the linked SDK recorded in the executable.
sdk_version=$(xcrun --sdk macosx --show-sdk-version)
minimum_os=$(/usr/libexec/PlistBuddy -c 'Print LSMinimumSystemVersion' macos/Info.plist)
swift build -c release --product IconKiln \
  -Xlinker -platform_version -Xlinker macos -Xlinker "$minimum_os" -Xlinker "$sdk_version"
bin=$(swift build -c release --show-bin-path)
linked_sdk=$(xcrun vtool -show-build "$bin/IconKiln" | awk '$1 == "sdk" {print $2}')
if [[ "${linked_sdk%.0}" != "${sdk_version%.0}" ]]; then
  echo "Expected macOS SDK $sdk_version in IconKiln, found $linked_sdk" >&2
  exit 1
fi
out=dist/macos
mkdir -p "$out"
scratch=$(mktemp -d)
trap 'rm -rf "$scratch"' EXIT
app="$scratch/Icon Kiln.app"
mkdir -p "$app/Contents/MacOS" "$app/Contents/Resources"
cp "$bin/IconKiln" "$app/Contents/MacOS/"
cp macos/Info.plist "$app/Contents/"
cp -R Sources/IconKilnCore/Resources/*.lproj "$app/Contents/Resources/"
cp LICENSE NOTICE.md "$app/Contents/Resources/"
# Xcode 27 can compile this Composer document with its refractivity setting.
# The same Apple-rendered design supplies the classic icon on every toolchain.
if (( ${sdk_version%%.*} >= 27 )); then
  mkdir "$scratch/catalog"
  xcrun actool "$PWD/macos/AppIcon.icon" --compile "$scratch/catalog" \
    --output-format human-readable-text --notices --warnings \
    --app-icon AppIcon --target-device mac --platform macosx \
    --minimum-deployment-target "$minimum_os" --output-partial-info-plist "$scratch/icon-info.plist"
  cp "$scratch/catalog/Assets.car" "$app/Contents/Resources/"
else
  /usr/libexec/PlistBuddy -c 'Delete :CFBundleIconName' "$app/Contents/Info.plist"
fi
build_icon() {
  local name=$1 source=$2 iconset edge scale suffix pixels
  iconset="$scratch/$name.iconset"
  mkdir "$iconset"
  for edge in 16 32 128 256 512; do
    for scale in 1 2; do
      suffix=""
      if [[ "$scale" == 2 ]]; then suffix="@2x"; fi
      pixels=$((edge * scale))
      sips -z "$pixels" "$pixels" "$source" \
        --out "$iconset/icon_${edge}x${edge}${suffix}.png" > /dev/null
    done
  done
  iconutil -c icns "$iconset" -o "$app/Contents/Resources/$name.icns"
}
build_icon AppIcon macos/app-icon.png
# AppKit supports SVG gradients and reusable paths that sips may fail to decode.
swift - macos/project-icon.svg "$scratch/project-icon.png" <<'SWIFT'
import AppKit
guard let image = NSImage(contentsOfFile: CommandLine.arguments[1]),
      let tiff = image.tiffRepresentation, let bitmap = NSBitmapImageRep(data: tiff),
      let png = bitmap.representation(using: .png, properties: [:])
else { fatalError("Could not render the project icon") }
try png.write(to: URL(fileURLWithPath: CommandLine.arguments[2]))
SWIFT
build_icon IconKilnProject "$scratch/project-icon.png"
codesign --force --sign - "$app"
codesign --verify --strict "$app"
zip="icon-kiln-macos-$(uname -m).zip"
ditto -c -k --norsrc --keepParent "$app" "$scratch/$zip"
# Replace only the generated bundle, after its replacement has passed codesign.
if [[ -e "$out/Icon Kiln.app" ]]; then mv "$out/Icon Kiln.app" "$scratch/previous.app"; fi
if ! mv "$app" "$out/Icon Kiln.app"; then
  if [[ -d "$scratch/previous.app" ]]; then mv "$scratch/previous.app" "$out/Icon Kiln.app"; fi
  exit 1
fi
mv "$scratch/$zip" "$out/$zip"
(cd "$out" && shasum -a 256 "$zip" > "$zip.sha256")
bash Scripts/CheckMacOSPackage.sh "$out"
