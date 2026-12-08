#!/usr/bin/env bash
# Run against the disposable Docker container started by the deployment workflow.
set -euo pipefail
origin=http://127.0.0.1:10000
scratch=$(mktemp -d)
trap 'rm -rf "$scratch"' EXIT

resize() {
  local name=$1 jar="$scratch/$1.cookies" resource
  resource=$(curl -fsS -c "$jar" -H 'Content-Type: image/png' \
    --data-binary "@experiments/apple-icon/samples/$name.png" \
    "$origin/api/images?size=1024" | jq -er '.path')
  curl -fsS -o /dev/null -b "$jar" "$origin$resource?download=1"
  curl -fsS -o /dev/null -X DELETE -b "$jar" "$origin$resource"
}

cpu_usec() {
  docker exec kiln cat /sys/fs/cgroup/cpu.stat | awk '$1 == "usage_usec" {print $2}'
}

record() {
  local label=$1 start=$2
  local end peak
  end=$(cpu_usec)
  peak=$(docker exec kiln cat /sys/fs/cgroup/memory.peak)
  echo "$label: cpu_usec=$((end - start)) container_peak_bytes=$peak"
}

start=$(cpu_usec)
resize photo
record single "$start"

start=$(cpu_usec)
resize logo & logo_pid=$!
resize photo & photo_pid=$!
wait "$logo_pid"
wait "$photo_pid"
record pair "$start"
