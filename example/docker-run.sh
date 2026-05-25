#!/usr/bin/env bash
set -euo pipefail

image="${IMMUANNOT_IMAGE:-immuannot:gfe-graph}"
script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
input="${1:-/example/test.fa.gz}"
outpref="${2:-/example/immuannot-out}"
refdir="${IMMUANNOT_REFDIR:-/refdata/Data-2024Feb02}"
threads="${IMMUANNOT_THREADS:-3}"

docker run --rm \
  -u "$(id -u):$(id -g)" \
  -v "${script_dir}:/example" \
  "${image}" \
  -c "${input}" \
  -r "${refdir}" \
  -o "${outpref}" \
  -t "${threads}"
