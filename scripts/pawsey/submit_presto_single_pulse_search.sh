#!/bin/bash
#SBATCH --cpus-per-task=1
#SBATCH --mem=400GB
#SBATCH --job-name=presto_sps
#SBATCH --output=submit_process_tied_array_fil_file_%x-%j.out
#SBATCH --error=submit_process_tied_array_fil_file_%x-%j.err
#SBATCH --partition=highmem
#SBATCH --time=24:00:00

# export PRESTO=/software/projects/mwasci/msok/PRESTO/presto-src
# module unuse /software/setonix/2025.08/modules/zen3/gcc/14.2.0/astro-applications
# module load presto/5.0.1
# module load py-numpy/2.1.2
# module load py-scipy/1.16.3
# module load pawseyenv/2026.11 psr-search/2026-11-05 
# source /software/projects/mwasci/msok/PRESTO/presto_vnenv/bin/activate

# 2026.11 stack :
# salloc --time 4:00:00 --nodes=1 --mem 128GB
module load psr-search/2026-11-05
unset PYTHONPATH PYTHONHOME

single_pulse_search.py -h

thresh_sigma=5
if [[ -n "$1" && "$1" != "-" ]]; then
   thresh_sigma=$1
fi

filfile=1475956112_ALL_beam00.fil
if [[ -n "$2" && "$2" != "-" ]]; then
   filfile="$2"
fi
rfimask_file=${filfile%%.fil}
rfimask_file_full=${filfile%%.fil}_rfifind.mask # updated_rfifind.mask

numdms=10
if [[ -n "$3" && "$3" != "-" ]]; then
   numdms=$3
fi

dmstep=0.01
if [[ -n "$4" && "$4" != "-" ]]; then
   dmstep=$4
fi

dmstart=56.65
if [[ -n "$5" && "$5" != "-" ]]; then
   dmstart=$5
fi

nsub=64
if [[ -n "$6" && "$6" != "-" ]]; then
   nsub=$6
fi

outdir=presto_sps_thresh${thresh_sigma}_numdms${numdms}_dmstep${dmstep}
if [[ -n "$7" && "$7" != "-" ]]; then
   outdir="$7"
fi

rfifind_options=""
if [[ -n "$8" && "$8" != "-" ]]; then
   rfifind_options="$8"
fi


echo "##########################################"
echo "PARAMETERS of submit_presto_single_pulse_search.sh :"
echo "thresh_sigma = $thresh_sigma"
echo "filfile      = $filfile -> rfimask_file = $rfimask_file"
echo "dmstart      = $dmstart"
echo "numdms       = $numdms"
echo "dmstep       = $dmstep"
echo "nsub         = $nsub"
echo "outdir       = $outdir"
echo "rfifind_options = $rfifind_options"
echo "##########################################"

if [ -d "$outdir" ] && [ -n "$(find "$outdir" -maxdepth 1 -name '*.dat' -print -quit 2>/dev/null)" ]; then
   echo "INFO : directory $outdir already exists -> processing skipped"
else
   mkdir -p ${outdir}
   
   # RFI flagging :
   if [[ -s ${rfimask_file_full} || -d ${rfimask_file_full} ]]; then
      echo "INFO : file ${rfimask_file_full} already exists -> RFI flagging skipped"
   else
      echo "rfifind ${rfifind_options} -time 2.0 -o ${rfimask_file} ${filfile}"
      rfifind ${rfifind_options} -time 2.0 -o ${rfimask_file} ${filfile}
   fi

   # prepsubband :
   # WARNING : order of parameters matter, see point 4. in https://github.com/scottransom/presto/issues/33
   # removed -o ${outdir} -> saving to local dir (see cd ${outdir}/)
   current_path=`pwd`
   echo "prepsubband -lodm $dmstart -numdms $numdms -nsub ${nsub} -dmstep ${dmstep} -mask ${rfimask_file_full} -o \"${outdir}/\" ${filfile}"
   prepsubband -lodm $dmstart -numdms $numdms -nsub ${nsub} -dmstep ${dmstep} -mask ${rfimask_file_full} -o "${outdir}/" ${filfile}
fi

# single pulse searches :
cd ${outdir}/
for datfile in `ls *.dat`
do  
   echo "single_pulse_search.py --threshold=${thresh_sigma} --nobadblocks ${datfile}"
   single_pulse_search.py --threshold=${thresh_sigma} --nobadblocks ${datfile}
done

# merging all single pulses to a single plot:
echo "python single_pulse_search.py _DM*.??*.singlepulse"
python single_pulse_search.py _DM*.??*.singlepulse

echo "ps2pdf _singlepulse.ps singlepulse_thresh${thresh_sigma}.pdf"
ps2pdf _singlepulse.ps singlepulse_thresh${thresh_sigma}.pdf

cd -

