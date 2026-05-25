#!/usr/bin/env bash
set -euo pipefail

script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
scripts_root="$(cd "${script_dir}/.." && pwd)"

hla_dat=""
kir_dat=""
c4_dat="${script_dir}/c4a.gb"
outdir=""
include_curated_drb3=true

usage() {
  cat <<EOF
Usage: $0 --hla-dat PATH --kir-dat PATH --outdir DIR [OPTIONS]

Build an Immuannot reference directory from explicit IPD DAT files.

Required:
  --hla-dat PATH      IMGT/HLA hla.dat for the desired release
  --kir-dat PATH      IPD-KIR kir.dat for the desired release
  --outdir DIR        output reference directory

Options:
  --c4-dat PATH       C4 GenBank file (default: bundled c4a.gb)
  --no-curated-drb3   do not append bundled curated DRB3 records
  -h, --help          show this help

Example:
  $0 \\
    --hla-dat /work/dat/3640.hla.dat \\
    --kir-dat /work/dat/kir.dat \\
    --outdir /work/refdata/Data-HLA-3640
EOF
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --hla-dat)
      hla_dat="$2"
      shift 2
      ;;
    --kir-dat)
      kir_dat="$2"
      shift 2
      ;;
    --c4-dat)
      c4_dat="$2"
      shift 2
      ;;
    --outdir)
      outdir="$2"
      shift 2
      ;;
    --no-curated-drb3)
      include_curated_drb3=false
      shift
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    *)
      echo "Unexpected argument: $1" >&2
      usage >&2
      exit 2
      ;;
  esac
done

if [[ -z "${hla_dat}" || -z "${kir_dat}" || -z "${outdir}" ]]; then
  usage >&2
  exit 2
fi

for input in "${hla_dat}" "${kir_dat}" "${c4_dat}"; do
  if [[ ! -f "${input}" ]]; then
    echo "Input file does not exist: ${input}" >&2
    exit 1
  fi
done

mkdir -p "${outdir}"
bash "${scripts_root}/predata.sh" "${hla_dat}" "${kir_dat}" "${c4_dat}" "${outdir}"

if [[ "${include_curated_drb3}" == true ]]; then
  cat "${script_dir}/curated/DRB3.ele.csv" | gzip >> "${outdir}/alleles.csv.gz"
  cat "${script_dir}/curated/DRB3.new.fa" | gzip >> "${outdir}/gen.fa.gz"
  cat "${script_dir}/curated/DRB3.new.cds.fa" | gzip >> "${outdir}/CDSseq/HLA-DRB3.fa.gz"
fi
