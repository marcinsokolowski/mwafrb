#!/bin/bash
#SBATCH --cpus-per-task=1
#SBATCH --mem=400GB
#SBATCH --job-name=presto_sps
#SBATCH --output=submit_process_tied_array_fil_file_%x-%j.out
#SBATCH --error=submit_process_tied_array_fil_file_%x-%j.err
#SBATCH --partition=highmem
#SBATCH --time=24:00:00

export PRESTO=/software/projects/mwasci/msok/PRESTO/presto-src

# module unuse /software/setonix/2025.08/modules/zen3/gcc/14.2.0/astro-applications
# module load presto/5.0.1
# module load py-numpy/2.1.2
# module load py-scipy/1.16.3
module load pawseyenv/2026.11 psr-search/2026-11-05 

source /software/projects/mwasci/msok/PRESTO/presto_vnenv/bin/activate
single_pulse_search.py -h

psrname=B0531+21
if [[ -n "$1" && "$1" != "-" ]]; then
   psrname=$1
fi

filfile=updated.fil
if [[ -n "$2" && "$2" != "-" ]]; then
   filfile="$2"
fi
rfimask_file=${filfile%%.fil}_rfimask.mask

npart=40
if [[ -n "$3" && "$3" != "-" ]]; then
   npart=$3
fi

n=32
if [[ -n "$4" && "$4" != "-" ]]; then
   n=$4
fi

rfifind_options=""
if [[ -n "$5" && "$5" != "-" ]]; then
   rfifind_options="$5"
fi


echo "##########################################"
echo "PARAMETERS of presto_single_pulse_aavs2.sh :"
echo "psrname = $psrname"
echo "filfile      = $filfile -> rfimask_file = $rfimask_file"
echo "##########################################"

echo "readfile ${filfile}"
readfile ${filfile}

# RFI flagging :
if [[ -s ${rfimask_file}_rfifind.mask ]]; then
    echo "INFO : file ${rfimask_file} already exists -> RFI flagging skipped"
else
   echo "rfifind ${rfifind_options} -time 2.0 -o ${rfimask_file} ${filfile}"
   rfifind ${rfifind_options} -time 2.0 -o ${rfimask_file} ${filfile}
fi


# prepfold:
# WARNING : order of parameters matter, see point 4. in https://github.com/scottransom/presto/issues/33
# removed -o ${outdir} -> saving to local dir (see cd ${outdir}/)
current_path=`pwd`
# echo "prepfold -mask ${rfimask_file}_rfifind.mask -psr $psrname -debug -nopsearch -nodmsearch -nosearch -n 32 -npart ${npart} -start 0.08 ${filfile}"
# prepfold -mask ${rfimask_file}_rfifind.mask -psr $psrname -debug -nopsearch -nodmsearch -nosearch -n 32 -npart ${npart} -start 0.08 ${filfile}

echo "prepfold -mask ${rfimask_file}_rfifind.mask -psr ${psrname} -n 64 -npart 40 ${filfile}"
prepfold -mask ${rfimask_file}_rfifind.mask -psr ${psrname} -n 64 -npart 40 ${filfile}      # no -no*search flags
# or: prepfold -p 0.0338 -dm 56.77 -n 64 -npart 40 -nobary? (not an option) ...
