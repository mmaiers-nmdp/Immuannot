#!/bin/bash
for s in HLA-A HLA-B HLA-C
do
  out=out.{$s}.txt
  fa=test.${s}.fa.gz
  # for small ref data set
  ref=Data-2025Mar11.${s}-small;out=test.${s}-small
  echo time bash tools/immuannot.sh -c ${fa} -r ${ref} -o ${out} -t 5
  # for full A,B,C ref
  ref=Data-2025Mar12.${s};out=test.${s}
  echo time bash tools/immuannot.sh -c ${fa} -r ${ref} -o ${out} -t 5
done

