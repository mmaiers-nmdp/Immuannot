#! /bin/bash

## genotyping HLA alleles

tctg=$1
refdir=$2
outpref=$3
mm2thread=$4

overlap=$5
diff=$6

scriptpath=$(dirname $0)

# refs
eledat=${refdir}/alleles.csv.gz
genfa=${refdir}/gen.fa.gz
geneinfo=${refdir}/gene.names.txt.gz
allelerecord=${refdir}/alleles.csv.gz

#check input
for file in ${eledat} ${genfa} ${geneinfo} ${allelerecord}
do
  if [ ! -f ${file} ] ; then
    echo "${file} does not exist"
    echo "Check the input directory: ${refdir}"
    exit 1
  fi
done

mm2paf=${outpref}/mm2.ipd.gen.paf.gz

if true ; then
  # Run minimap2 for the gene seq data
  options="-t ${mm2thread} -I 10 -cx asm5 --cs --end-bonus=10 -v2"
  options="-t ${mm2thread} -I 10 -cx asm5 --cs --end-bonus=10 -v2 -s1000 -m500"
  minimap2 ${options} ${tctg} ${genfa} | gzip -c > ${mm2paf}
fi

## will generate *csv, *cds.fa, *cds.prot, and *.newgene.txt
searchTemplate="python3 ${scriptpath}/searchTemplate.py"
${searchTemplate} ${mm2paf} ${eledat} ${genfa} ${outpref} ${overlap} ${diff}


tcdsctg=${outpref}/cds.fa.gz
genelist=${outpref}/tmp.newgene.txt
calltmpfile=${outpref}/tmp.gene.csv

##annotation to gtf file
annot="python3 ${scriptpath}/annotIPDallele.py"
gtfout=${outpref}/tmp.ipd.gtf.gz
${annot} ${calltmpfile} ${allelerecord} ${geneinfo}| gzip -c > ${gtfout}

mv ${gtfout} ${outpref}.out.gtf.gz
rm ${outpref}/tmp* 
