#!/bin/bash

filfile=1475956112_ch133_beam00.fil
if [[ -n "$1" && "$1" != "-" ]]; then
   filfile="$1"
fi
# 1475956112_ch133_beam00.mask_rfifind.mask
maskfile=${filfile%%.fil}
maskfile_full=${filfile%%.fil}.mask_rfifind.mask


thresh_sigma=10
if [[ -n "$2" && "$2" != "-" ]]; then
   thresh_sigma=$2
fi

numdms=200
if [[ -n "$3" && "$3" != "-" ]]; then
   numdms=$3
fi

dmstep=1
if [[ -n "$4" && "$4" != "-" ]]; then
   dmstep=$4
fi

dmstart=0
if [[ -n "$5" && "$5" != "-" ]]; then
   dmstart=$5
fi

outdir=presto_sps_thresh${thresh_sigma}_numdms${numdms}_dmstep${dmstep}
if [[ -n "$6" && "$6" != "-" ]]; then
   outdir="$6"
fi

nsub_bands=256
if [[ -n "$7" && "$7" != "-" ]]; then
   nsub_bands=$7
fi

force=0

echo "##########################################"
echo "PARAMETERS of presto_single_pulse_aavs2.sh :"
echo "thresh_sigma = $thresh_sigma"
echo "filfile      = $filfile"
echo "dmstart      = $dmstart"
echo "numdms       = $numdms"
echo "dmstep       = $dmstep"
echo "outdir       = $outdir"
echo "nsub_bands   = $nsub_bands"
echo "##########################################"


echo "INFO : activating Python environment with PRESTO single pulse search enabled"
echo "source ~/msok_python38_env/bin/activate"
source ~/msok_python38_env/bin/activate

if [[ -f ${maskfile_full} && $force -le 0 ]]; then
   echo "INFO : mask file $maskfile already exists -> rfifind skipped"
else
   echo "rfifind -time 2.0 -o ${maskfile} $filfile"
   rfifind -time 2.0 -o ${maskfile} $filfile
fi 

current_path=`pwd`
mkdir -p ${outdir}/
echo "prepsubband -lodm $dmstart -numdms $numdms -nsub ${nsub_bands} -dmstep ${dmstep} -mask ${maskfile_full} -o "${outdir}/" ${filfile}"
prepsubband -lodm $dmstart -numdms $numdms -nsub ${nsub_bands} -dmstep ${dmstep} -mask ${maskfile_full} -o "${outdir}/" ${filfile}

presto_path=`which single_pulse_search.py`
# single pulse searches :
cd ${outdir}/
for datfile in `ls *.dat`
do  
  echo "python $presto_path --threshold=${thresh_sigma} --nobadblocks ${datfile}"
  python $presto_path --threshold=${thresh_sigma} --nobadblocks ${datfile}
done

# merging all single pulses to a single plot:
echo "python $presto_path _DM*.??*.singlepulse"
python $presto_path _DM*.??*.singlepulse

echo "ps2pdf _singlepulse.ps singlepulse_thresh${thresh_sigma}.pdf"
ps2pdf _singlepulse.ps singlepulse_thresh${thresh_sigma}.pdf

