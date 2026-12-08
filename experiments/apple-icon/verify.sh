#!/bin/bash
set -eu
run=${1:?Pass the directory printed by generate.ts}
tool=${ICTOOL:-/Applications/Icon Composer.app/Contents/Executables/ictool}
"$tool" --version
for sample in layered logo photo; do
  dir="$run/$sample"
  project="$dir/project"
  icon="$project/IconProbe/AppIcon.icon"
  # Earlier runs used Probe as the Xcode source group.
  if [[ ! -d "$project/IconProbe" && -d "$project/Probe" ]]; then
    icon="$project/Probe/AppIcon.icon"
  fi
  mkdir -p "$dir/renders"
  for generation in 26 27; do
    for appearance in Default Dark Mono; do
      png="$dir/renders/$generation-$appearance.png"
      "$tool" "$icon" --export-image --output-file "$png" --platform macOS \
        --rendition "$appearance" --width 256 --height 256 --scale 1 --design-generation "$generation"
      test -s "$png"
    done
  done
  xcodebuild -project "$project/IconProbe.xcodeproj" -scheme IconProbe \
    -configuration Release -destination 'platform=macOS' -derivedDataPath "$dir/build" \
    CODE_SIGN_IDENTITY=- CODE_SIGNING_ALLOWED=YES build > "$dir/build.log"
  app="$dir/build/Build/Products/Release/IconProbe.app"
  test -x "$app/Contents/MacOS/IconProbe"
  test -s "$app/Contents/Resources/Assets.car"
  /usr/libexec/PlistBuddy -c 'Print CFBundleIconName' "$app/Contents/Info.plist" | grep -qx AppIcon
  echo "$sample: $app"
done
node experiments/apple-icon/check-renders.mjs "$run"
