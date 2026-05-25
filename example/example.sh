#!/usr/bin/env bash
set -euo pipefail

script="${IMMUANNOT_SCRIPT:-/opt/immuannot/scripts/immuannot.sh}"
ctg="${1:-/example/test.fa.gz}"
refdir="${2:-/refdata/Data-2024Feb02}"
outpref="${3:-/example/immuannot-out}"
threads="${4:-3}"

bash "${script}" \
  -c "${ctg}" \
  -r "${refdir}" \
  -o "${outpref}" \
  -t "${threads}"
