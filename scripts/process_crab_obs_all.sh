#!/bin/bash

# TODO: create new non-Crab specific version
# TODO: also de-hardcode frequency dependence 
# TODO: test new code by Bradley

template="1475956112_ch???_beam00.fil"
if [[ -n "$1" && "$1" != "-" ]]; then
   template="$1"
fi

outfil=1475956112_ALL_beam00.fil
if [[ -n "$2" && "$2" != "-" ]]; then
   outfil="$2"
fi

new_code=0
if [[ -n "$3" && "$3" != "-" ]]; then
   new_code=$3
fi


for filfile in `ls ../${template}`
do
   echo "ln -sf ${filfile}"
   ln -sf ${filfile}
done

export PATH=/software/projects/pawsey1154/msok/github/mwafrb/src:/software/projects/pawsey1154/msok/github/mwafrb/scripts:$PATH
if [[ $new_code -gt 0 ]]; then
   # just code for merge filter bank files: (program merge_coarse_channels)
   echo "USING NEW CODE !!!"
   export PATH=/software/projects/pawsey1154/msok/github/merge_coarse_channels/build:$PATH
else
   echo "OLD MERGE CODE !!!"
fi   


module load cpe/25.03 
module swap pawseyenv/2026.11 pawseyenv/2025.08 
module load gcc-native/14.2
module load msfitslib/devel 
module load cfitsio/4.4.0

which merge_coarse_channels

fillist=`ls ${template} | awk '{printf("%s,",$1);}'`

echo "merge_coarse_channels ${fillist} ${outfil}"
merge_coarse_channels ${fillist} ${outfil}

echo "update_fil_header ${outfil} -t 30 -r 053431.973 -d 220052.06"
update_fil_header ${outfil} -t 30 -r 053431.973 -d 220052.06

# TODO: 156×1.28+0.64-0.0064÷2
path=`which fix_fch1_foff_SIMPLE.py`
echo "python3 ${path} updated.fil 200.3168 0.0064"
python3 ${path} updated.fil 200.3168 0.0064 # 6channels : 177.2768 0.0064

echo "readfile updated.fil"
readfile updated.fil

echo "prepfold -timing B0531+21.eph -debug -n 32 -npart 40 -nsub 20 updated.fil"
prepfold -timing B0531+21.eph -debug -n 32 -npart 40 -nsub 20 updated.fil




