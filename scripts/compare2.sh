#!/bin/bash

#SBATCH --account=pawsey1154
#SBATCH --time=23:59:00
#SBATCH --nodes=1
#SBATCH --tasks-per-node=1
#SBATCH --mem=200gb
#SBATCH --output=./compare.o%j
#SBATCH --error=./compare.e%j
#SBATCH --export=NONE

# module load msfitslib/devel

module load cpe/25.03 
module swap pawseyenv/2026.11 pawseyenv/2025.08 
module load gcc-native/14.2

module load msfitslib/master-ittkjmq

date

for filfile in `ls 1469203416_ALL_beam00.fil`
do
   echo
   date
#   echo "diff ${filfile} ../${filfile}"
#   diff ${filfile} ../${filfile}

# Skip the first 1000 bytes (header) and compare
    if cmp -i 1000 "$filfile" "../$filfile"; then
        echo "RESULT: IDENTICAL"
    else
        echo "RESULT: DIFFERENT (exit code $?)"
    fi
done

echo "Finished at:"
date
