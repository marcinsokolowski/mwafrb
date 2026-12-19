#!/bin/bash
#SBATCH --cpus-per-task=1
#SBATCH --mem=400GB
#SBATCH --job-name=process_tied_array_fil_file
#SBATCH --output=submit_process_tied_array_fil_file_%x-%j.out
#SBATCH --error=submit_process_tied_array_fil_file_%x-%j.err
#SBATCH --partition=highmem
#SBATCH --time=24:00:00

# 2025.08 software stack
module load cpe/25.03 
module swap pawseyenv/2026.11 pawseyenv/2025.08 
module load gcc-native/14.2


# temporary:
export PATH=~/github/mwafrb/scripts/:$PATH

obsid=1469204016
if [[ -n "$1" && "$1" != "-" ]]; then
   obsid=$1
fi

jobid=1073848
if [[ -n "$2" && "$2" != "-" ]]; then
   jobid=$2
fi

start_ch=133
if [[ -n "$3" && "$3" != "-" ]]; then
   start_ch=$3
fi

new_code=0
if [[ -n "$4" && "$4" != "-" ]]; then
   new_code=$4
fi

channel_count=24
if [[ -n "$5" && "$5" != "-" ]]; then
   channel_count=$5
fi



if [[ $jobid -gt 0 ]]; then
   if [[ -s ${obsid}_${jobid}_MWAX_BEAMFORMER.tar ]]; then
      echo "File ${obsid}_${jobid}_MWAX_BEAMFORMER.tar exists -> no need to copy"
   else
      echo "cp /scratch/mwavcs/asvo/${jobid}/${obsid}_${jobid}_MWAX_BEAMFORMER.tar ."
      cp /scratch/mwavcs/asvo/${jobid}/${obsid}_${jobid}_MWAX_BEAMFORMER.tar .
   
      echo "tar xvf ${obsid}_${jobid}_MWAX_BEAMFORMER.tar"
      tar xvf ${obsid}_${jobid}_MWAX_BEAMFORMER.tar
   fi
else
   echo "JOBID = $jobid < 0 : no need to prepare data, assuming it's all there"
fi

# load modules required for running_median program
module load msfitslib/devel
which running_median
running_median 

# module load cfitsio/3.49
# module load libnova/0.15.0-iwh6cpn
# module load fftw/3.3.10

# old code path to have also running_median etc:
# Due to problem with ownership using home directory compilation
# export PATH=/software/projects/pawsey1154/msok/github/mwafrb/src:$PATH
export PATH=/home/msok/github/mwafrb/src:$PATH

if [[ $new_code -gt 0 ]]; then
   # just code for merge filter bank files: (program merge_coarse_channels)
   echo "USING NEW CODE !!!"
   export PATH=/software/projects/pawsey1154/msok/github/merge_coarse_channels/build:$PATH
else
   echo "OLD MERGE CODE !!!"
fi   

echo "which merge_coarse_channels"
which merge_coarse_channels
ls -al `which merge_coarse_channels`

dumpfilfile_float -h
merge_coarse_channels -h 

echo "process_tied_array_fil_file.sh \"${obsid}_ch%d_beam00.fil\" ${start_ch} - - - - ${channel_count}"
process_tied_array_fil_file.sh "${obsid}_ch%d_beam00.fil" ${start_ch} - - - - ${channel_count}
