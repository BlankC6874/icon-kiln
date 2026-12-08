#!/bin/bash
set -eu
# Start with the two archives saved by the workbench's M3 walkthrough.
input=${1:?Pass the directory containing app-icon.zip and icon-layers.zip}
repo=$(cd "$(dirname "$0")/.." && pwd)
run=$(mktemp -d "$input/check-XXXXXX")
experiment="$repo/Experiments/AppleIcon"
mkdir "$run/project"
cp -R "$experiment/IconProbe" "$experiment/IconProbe.xcodeproj" "$run/project/"
unzip -q "$input/app-icon.zip" -d "$run/project/IconProbe"
unzip -q "$input/icon-layers.zip" -d "$run"
tool=${ICTOOL:-/Applications/Icon Composer.app/Contents/Executables/ictool}
icon="$run/project/IconProbe/AppIcon.icon"
python3 - "$icon" "$run/Icon-Layers" "$experiment/Samples" <<'PY'
import json, pathlib, sys
import xml.etree.ElementTree as xml
icon, materials, samples = map(pathlib.Path, sys.argv[1:])
layers = json.loads((icon / 'icon.json').read_text())['groups'][0]['layers']
records = json.loads((materials / 'layers.json').read_text())['layers']
assert [layer['name'] for layer in layers] == ['front.svg', 'back.svg']
assert len(records) == 2
assert records[0]['solid'] == layers[0]['fill']['solid']
assert 'fill' not in layers[1]
for layer, record in zip(layers, records):
    assert layer['name'] == record['name']
    a = icon / 'Assets' / layer['image-name']
    b = materials / record['asset']
    assert xml.canonicalize(from_file=a) == xml.canonicalize(from_file=b)
    assert (samples / layer['name']).read_bytes() == (materials / record['source']).read_bytes()
PY
for generation in 26 27; do
  for appearance in Default Dark Mono; do
    image="$run/$generation-$appearance.png"
    "$tool" "$icon" --export-image --output-file "$image" --platform macOS --rendition "$appearance" \
      --width 256 --height 256 --scale 1 --design-generation "$generation"
    node -e 'const fs=require("node:fs"), {PNG}=require("pngjs");const p=PNG.sync.read(fs.readFileSync(process.argv[1]));if(p.width!==256||p.height!==256||p.data[3]!==0||p.data[(128*256+128)*4+3]!==255)process.exit(1)' "$image"
  done
done
xcodebuild -quiet -project "$run/project/IconProbe.xcodeproj" -scheme IconProbe -configuration Release \
  -destination 'platform=macOS' -derivedDataPath "$run/build" CODE_SIGN_IDENTITY=- build
test -s "$run/build/Build/Products/Release/IconProbe.app/Contents/Resources/Assets.car"
echo "Verified two layers, original sources, six Apple renders and compiled icon: $run"
