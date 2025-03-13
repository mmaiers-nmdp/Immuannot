#! /bin/bash

# Extract gene seq and CDS seq from IDP-HLA data base
# from the downloaded hla.dat

hladat=$1
refdir=$2

scriptpath=$(dirname $0)

easyhla="python3 ${scriptpath}/easyipd/easyIPD.py"

## switches
formatIPDgeneStruct=true
generateGeneInformation=true
extractIPDgeneSeq=true
extractIPDCDSseq=true
simpleStatistics=true


if ! test -d ${refdir}; then
  mkdir -p ${refdir}
fi

## extract gene elements for selected alleles
gcsv=${refdir}/alleles.csv.gz
if ${formatIPDgeneStruct} ; then
  cat ${hladat} | ${easyhla} --elements | gzip -c > ${gcsv}
fi

## extract all gene names and add index
if ${generateGeneInformation} ; then
  datapref="IA"
  read -a genes <<< `zcat  ${gcsv} | cut -f1,2 | sort | uniq \
    | sed 's/gene=//g' | sed 's/\tversion=/,/g' | tr '\n' ' '`
  echo -n '' | gzip -c > ${refdir}/gene.names.txt.gz
  i=0
  for g in ${genes[@]}
  do
    i=$((i + 1))
    if [ ${i} -lt 10 ] ; then
      s="00000"${i}
    elif [ ${i} -lt 100 ] ; then
      s="0000"${i}
    else
      s=${i}
    fi
      echo ${g},${datapref}G${s},${datapref}T${s} \
        | gzip >> ${refdir}/gene.names.txt.gz
  done
fi

##extract complete allele seqs with introns
gfa=${refdir}/gen.fa.gz
if ${extractIPDgeneSeq} ; then
  zgrep -v "partial" ${gcsv} | grep -v "intron=NA" \
    | cut -f 4 | sed "s/allele=//g" > ${refdir}/alleles.gene.txt
  zgrep -v "partial" ${gcsv} | grep "intron=NA" | grep "nexon=1" \
    | cut -f 4 | sed "s/allele=//g" >> ${refdir}/alleles.gene.txt
  cat ${hladat} \
    | ${easyhla} --geneSeq --alleleF ${refdir}/alleles.gene.txt \
    | gzip -c > ${gfa}
fi

## extract cds seqs
cdsdir=${refdir}/CDSseq
if ${extractIPDCDSseq} ; then
  if ! test -d ${cdsdir}; then
    mkdir -p ${cdsdir}
  fi
  read -d '\r' -a genes <<< `zcat ${refdir}/gene.names.txt.gz | grep -v "^C4" \
    | cut -f1 -d','`
  for g in ${genes[@]}
  do
    echo ${g}
    zcat  ${gcsv} | grep -w "gene=${g}" | cut -f3 | sed "s/ID=//g" > tmp.cds.allele
    cfa=${cdsdir}/${g}.fa.gz
    cat ${hladat} \
      | ${easyhla} --cdsSeq --alleleF tmp.cds.allele | gzip -c > ${cfa}
    rm tmp.cds.allele
  done
fi
