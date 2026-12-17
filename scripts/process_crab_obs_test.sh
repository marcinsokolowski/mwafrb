#!/bin/bash

ln -sf ../1475956112_ch133_beam00.fil
ln -sf ../1475956112_ch134_beam00.fil
ln -sf ../1475956112_ch135_beam00.fil
ln -sf ../1475956112_ch136_beam00.fil
ln -sf ../1475956112_ch137_beam00.fil
ln -sf ../1475956112_ch138_beam00.fil

export PATH=/software/projects/pawsey1154/msok/github/mwafrb/src:$PATH

which merge_coarse_channels


echo "merge_coarse_channels 1475956112_ch133_beam00.fil,1475956112_ch134_beam00.fil,1475956112_ch135_beam00.fil,1475956112_ch136_beam00.fil,1475956112_ch137_beam00.fil,1475956112_ch138_beam00.fil 1475956112_ch133-138_beam00.fil"
merge_coarse_channels 1475956112_ch133_beam00.fil,1475956112_ch134_beam00.fil,1475956112_ch135_beam00.fil,1475956112_ch136_beam00.fil,1475956112_ch137_beam00.fil,1475956112_ch138_beam00.fil 1475956112_ch133-138_beam00.fil

echo "update_fil_header 1475956112_ch133-138_beam00.fil -t 30 -r 053431.973 -d 220052.06"
update_fil_header 1475956112_ch133-138_beam00.fil -t 30 -r 053431.973 -d 220052.06

echo "python3 ~/github/mwafrb/scripts/fix_fch1_foff_SIMPLE.py updated.fil 177.2768 0.0064"
python3 ~/github/mwafrb/scripts/fix_fch1_foff_SIMPLE.py updated.fil 177.2768 0.0064

echo "readfile updated.fil"
readfile updated.fil

echo "prepfold -timing B0531+21.eph -debug -n 32 -npart 40 -nsub 20 updated.fil"
prepfold -timing B0531+21.eph -debug -n 32 -npart 40 -nsub 20 updated.fil




