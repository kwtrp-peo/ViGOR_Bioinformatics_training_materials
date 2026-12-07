#!/usr/bin/env bash
#SBATCH --job-name=vigor_test
#SBATCH --partition=longrun
#SBATCH --output=logs/vigor_kraken.out
#SBATCH --error=logs/vigor_kraken.err
#SBATCH --time=00:10:00
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=2
#SBATCH --mem=20G

# Identify the organisms in each sample and estimate their abundance
# Tools: Kraken 2 (classifies reads), Bracken (estimates abundance)
#        and Krona (draws an interactive chart)
# How to run (from the main project folder):
#   sbatch scripts/taxonomy.sh
source ~/.bashrc
mamba activate metagenomics
# Stop immediately if any command fails
set -e

# Move to the main project folder
cd "$(dirname "$0")/.."

# Settings
INPUT="/home/vigor_trainees/$USER/ViGOR_Bioinformatics_training_materials/metagenomics/results/qc/trimmed"
OUTPUT="/home/vigor_trainees/$USER/ViGOR_Bioinformatics_training_materials/metagenomics/results"
DATABASE="/home/vigor_trainees/minikraken2_v2_8GB_201904_UPDATE"
THREADS=8          # number of processor cores to use
READ_LENGTH=150    # sequencing read length, used by Bracken
LEVEL="S"          # S = species
THRESHOLD=0        # minimum reads a species needs before Bracken adjusts it

# Create the output folders
mkdir -p "$OUTPUT/kraken2/classifications" "$OUTPUT/kraken2/reports" "$OUTPUT/bracken" "$OUTPUT/results/krona"

# Repeat the steps below for every forward (R1) file
for R1 in "$INPUT"/*_R1.trimmed.fastq.gz
do
    # Stop if there are no R1 files
    if [ ! -f "$R1" ]; then
        echo "ERROR: no trimmed R1 files found in $INPUT"
        exit 1
    fi

    # Get the sample name and find the matching reverse (R2) file
    NAME=$(basename "$R1")
    SAMPLE="${NAME%%_R1*}"
    R2="$INPUT/${SAMPLE}_R2.trimmed.fastq.gz"

    if [ ! -s "$R2" ]; then
        echo "ERROR: R2 file is missing or empty: $R2"
        exit 1
    fi

    # Names for the output files
    CLASSIFICATION="/home/vigor_trainees/$USER/ViGOR_Bioinformatics_training_materials/metagenomics/results/kraken2/classifications/${SAMPLE}.kraken"
    REPORT="/home/vigor_trainees/$USER/ViGOR_Bioinformatics_training_materials/metagenomics/results/kraken2/reports/${SAMPLE}.report"
    ABUNDANCE="/home/vigor_trainees/$USER/ViGOR_Bioinformatics_training_materials/metagenomics/results/bracken/${SAMPLE}.bracken"
    KRONA_INPUT="/home/vigor_trainees/$USER/ViGOR_Bioinformatics_training_materials/metagenomics/results/krona/${SAMPLE}.krona_input.tsv"
    KRONA_CHART="/home/vigor_trainees/$USER/ViGOR_Bioinformatics_training_materials/metagenomics/results/krona/${SAMPLE}.krona.html"

    echo "Processing sample: $SAMPLE"

    # Step 1: classify the reads with Kraken 2
    kraken2 --db "$DATABASE" --threads "$THREADS" --paired --gzip-compressed \
        --report "$REPORT" --output "$CLASSIFICATION" "$R1" "$R2"

    # Step 2: estimate species abundance with Bracken
    bracken -d "$DATABASE" -i "$REPORT" -o "$ABUNDANCE" \
        -r "$READ_LENGTH" -l "$LEVEL" -t "$THRESHOLD"

    # Step 3: keep classified reads (C) and save their read ID and taxon ID
    awk '$1 == "C" { print $2 "\t" $3 }' "$CLASSIFICATION" > "$KRONA_INPUT"

    # Step 4: make the Krona chart
    #   -q 1 = read ID is in column 1, -t 2 = taxon ID is in column 2
    ktImportTaxonomy -q 1 -t 2 -o "$KRONA_CHART" "$KRONA_INPUT"

    echo "Finished sample: $SAMPLE"
done

echo "All done! Results are in the results folder"
