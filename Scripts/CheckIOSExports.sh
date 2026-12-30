#!/bin/bash
set -euo pipefail
# Use two fresh copies of the same target so neither icon can mask the other.
input=${1:?Pass a directory containing app-icon.zip and app-icon-set.zip}
run=$(mktemp -d "$input/check-ios-XXXXXX")
repo=$(cd "$(dirname "$0")/.." && pwd)
probe="$repo/Experiments/AppleIcon"
echo "iOS probe output: $run"
for kind in composer catalog; do
  mkdir -p "$run/$kind/IOSProbe" "$run/$kind/IOSProbe.xcodeproj"
  cp "$probe/IOSProbe/IOSProbe.swift" "$run/$kind/IOSProbe/"
  cp "$probe/IOSProbe.xcodeproj/project.pbxproj" "$run/$kind/IOSProbe.xcodeproj/"
done
node "$repo/Scripts/CheckIOSExports.mjs" "$input" "$run"

{
  sw_vers
  uname -m
  xcodebuild -version
  xcrun --sdk iphoneos --show-sdk-version
} | tee "$run/toolchain.log"
for kind in composer catalog; do
  root="$run/$kind"
  if ! xcodebuild -project "$root/IOSProbe.xcodeproj" -scheme IOSProbe -configuration Release \
    -destination 'generic/platform=iOS' -derivedDataPath "$root/build" \
    CODE_SIGNING_ALLOWED=NO build > "$root/build.log" 2>&1; then
    tail -40 "$root/build.log" >&2
    exit 1
  fi
  app="$root/build/Build/Products/Release-iphoneos/IOSProbe.app"
  test -x "$app/IOSProbe"
  test -s "$app/Assets.car"
  plutil -convert json -o "$root/info.json" "$app/Info.plist"
  xcrun assetutil --info "$app/Assets.car" > "$root/assets.json"
done
node "$repo/Scripts/CheckIOSExports.mjs" --compiled "$run"
