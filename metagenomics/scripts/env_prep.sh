#!/usr/bin/env bash

# env_prep.sh
# This script installs the software listed in envs/metagenomics.yml
# into a new environment (a separate "toolbox" for this project).
#
# How to run it (from the main project folder):
#   bash scripts/env_prep.sh if running it on your local pc
#   sbatch scripts/env_prep.sh if running the script on the hpc: This will submit the job via the slurm scheduler
source ~/.bashrc

# Stop immediately if any command fails
set -e

# Tell the computer where to find mamba
export PATH="$HOME/miniforge3/bin:$PATH"

# Move to the main project folder (one level above this script's folder)
cd "$(dirname "$0")/.."

# Create the environment from the list of software in the YAML file
mamba env create -f envs/metagenomics.yml

# Tell the user what to do next
echo "Done! Now type this to start using it:"
echo "    mamba activate metagenomics"
