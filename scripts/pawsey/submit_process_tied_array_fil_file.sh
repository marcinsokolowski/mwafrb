#!/bin/bash
#SBATCH --cpus-per-task=1
#SBATCH --mem=400GB
#SBATCH --job-name=process_tied_array_fil_file
#SBATCH --output=submit_process_tied_array_fil_file_%x-%j.out
#SBATCH --error=submit_process_tied_array_fil_file_%x-%j.err
#SBATCH --partition=highmem
#SBATCH --time=24:00:00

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

scripts_dir=/software/projects/pawsey1154/msok/github/mwafrb/scripts/
if [[ -n "$6" && "$6" != "-" ]]; then
   scripts_dir="$6"
fi



# prepare data in a right directory:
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

# start processing:
# cho "process_tied_array_fil_file.sh \"${obsid}_ch%d_beam00.fil\" ${start_ch} - - - - ${channel_count}"
# process_tied_array_fil_file.sh "${obsid}_ch%d_beam00.fil" ${start_ch} - - - - ${channel_count}

echo "${scripts_dir}/process_crab_obs_all.sh \"${obsid}_ch???_beam00.fil\" \"${obsid}_ALL_beam00.fil\" ${new_code}"
${scripts_dir}/process_crab_obs_all.sh "${obsid}_ch???_beam00.fil" "${obsid}_ALL_beam00.fil" ${new_code}

