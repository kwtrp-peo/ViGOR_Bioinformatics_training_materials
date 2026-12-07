#!/usr/bin/env bash
#SBATCH --job-name=vigor_test
#SBATCH --partition=longrun
#SBATCH --output=logs/vigor_test.out
#SBATCH --error=logs/vigor_test.err
#SBATCH --time=00:10:00
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=2
#SBATCH --mem=20G

# Quality control and trimming of paired-end reads
# Tools: FastQC (checks quality) and fastp (trims and filters)
# How to run (from the main project folder):
#   sbatch scripts/data_prep.sh
source ~/.bashrc
mamba activate metagenomics

# Stop immediately if any command fails
set -e

# Move to the main project folder
cd "$(dirname "$0")/.."

# Settings
INPUT="/home/vigor_trainees/$USER/ViGOR_Bioinformatics_training_materials/metagenomics/data/raw"
OUTPUT="/home/vigor_trainees/$USER/ViGOR_Bioinformatics_training_materials/metagenomics/results/qc"
THREADS=8    # number of processor cores to use

# Create the output folders
mkdir -p "$OUTPUT/fastqc_raw" "$OUTPUT/trimmed" "$OUTPUT/fastqc_trimmed" "$OUTPUT/reports"

# Repeat the steps below for every forward (R1) file
for R1 in "$INPUT"/*_R1*.fastq.gz
do
    # Stop if there are no R1 files
    if [ ! -f "$R1" ]; then
        echo "ERROR: no R1 files found in $INPUT"
        exit 1
    fi

    # Find the matching reverse (R2) file
    R2="${R1/_R1/_R2}"

    if [ ! -s "$R2" ]; then
        echo "ERROR: R2 file is missing or empty: $R2"
        exit 1
    fi

    # Get the sample name (the part of the file name before _R1)
    NAME=$(basename "$R1")
    SAMPLE="${NAME%%_R1*}"

    # Names for the trimmed files
    TRIM_R1="$OUTPUT/trimmed/${SAMPLE}_R1.trimmed.fastq.gz"
    TRIM_R2="$OUTPUT/trimmed/${SAMPLE}_R2.trimmed.fastq.gz"

    echo "Processing sample: $SAMPLE"

    # Step 1: check the quality of the raw reads
    fastqc --threads "$THREADS" --outdir "$OUTPUT/fastqc_raw" "$R1" "$R2"

    # Step 2: remove adapters and poor-quality reads
    #   quality 20            = a base below this score counts as poor
    #   unqualified limit 50  = discard reads with more than 50% poor bases
    #   length 100            = discard reads shorter than 100 bases
    fastp \
        --in1 "$R1" --in2 "$R2" \
        --out1 "$TRIM_R1" --out2 "$TRIM_R2" \
        --thread "$THREADS" \
        --detect_adapter_for_pe \
        --qualified_quality_phred 20 \
        --unqualified_percent_limit 50 \
        --length_required 100 \
        --html "$OUTPUT/reports/${SAMPLE}.fastp.html" \
        --json "$OUTPUT/reports/${SAMPLE}.fastp.json"

    # Step 3: check the quality of the trimmed reads
    fastqc --threads "$THREADS" --outdir "$OUTPUT/fastqc_trimmed" "$TRIM_R1" "$TRIM_R2"

    echo "Finished sample: $SAMPLE"
done

echo "All done! Results are in $OUTPUT"
