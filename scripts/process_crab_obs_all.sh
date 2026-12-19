#!/bin/bash

# TODO: create new non-Crab specific version
# TODO: also de-hardcode frequency dependence 
# TODO: test new code by Bradley

template="1475956112_ch???_beam00.fil"
if [[ -n "$1" && "$1" != "-" ]]; then
   template="$1"
fi

# NEW CODE : 1475956112_ALL_beam00_0001.fil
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
   # outfil=${outfil%%.fil}_beam00.fil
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

if [[ $new_code -gt 0 ]]; then
   outfil=${outfil%%.fil}_beam0001.fil
   echo "NEW CODE : actualy .fil file ${outfil}"
   
   # TODO: 156×1.28+0.64-0.0064÷2
   path=`which fix_fch1_foff.py`
   echo "python3 ${path} ${outfil} 200.3168 0.0064 -t 30 -ra 053431.973 -dec 220052.06"
   python3 ${path} ${outfil} 200.3168 0.0064 -t 30 -ra 053431.973 -dec 220052.06 # 6channels : 177.2768 0.0064
else
   echo "update_fil_header ${outfil} -t 30 -r 053431.973 -d 220052.06"
   update_fil_header ${outfil} -t 30 -r 053431.973 -d 220052.06

   # TODO: 156×1.28+0.64-0.0064÷2
   path=`which fix_fch1_foff_SIMPLE.py`
   echo "python3 ${path} updated.fil 200.3168 0.0064"
   python3 ${path} updated.fil 200.3168 0.0064 # 6channels : 177.2768 0.0064
fi   

# echo "readfile updated.fil"
# readfile updated.fil

# echo "prepfold -timing B0531+21.eph -debug -n 32 -npart 40 -nsub 20 updated.fil"
# prepfold -timing B0531+21.eph -debug -n 32 -npart 40 -nsub 20 updated.fil

##################################################### EXTRAS FOR QUALITY CHECKS ##########################################################################################################
# some extra checks:
total_power_file=${outfil%%fil}total_power
avg_file=${outfil%%fil}avg_spectrum
echo "dumpfilfile_float ${outfil} -n ${avg_file} -T 255 > dump.out 2>&1"
dumpfilfile_float ${outfil} -n ${avg_file} -T 255 > dump.out 2>&1

mkdir -p images
if [[ -n "$root_path" ]]; then
   root -b -q "plotspec_2integrations_freq.C(\"${avg_file}\")"
else
   echo "WARNING : CERN ROOT package not available to make the plots"
fi   

echo "running_median ${total_power_file} total_power_fil_RunningMedian5 -n 5 -D -1"
running_median ${total_power_file} total_power_fil_RunningMedian5 -n 5 -D -1
awk '{if( $1!="#" ){print $1" "$6;}}' total_power_fil_RunningMedian5_median.txt > total_power_fil_RunningMedian5_median.steps
awk '{if( $1!="#" && $6>0 ){print $1" "$2;}}' total_power_fil_RunningMedian5_median.txt > total_power_fil_RunningMedian5_median.steps_vs_timeindex

if [[ -n "$root_path" ]]; then
   root -b -q -l "plot_totalpower_vs_timeindex.C(\"${total_power_file}\",\"total_power_fil_RunningMedian5_median.steps_vs_timeindex\")"
else
   echo "WARNING : CERN ROOT package not available to make the plots"
fi
############################################################################################################################################################################################


