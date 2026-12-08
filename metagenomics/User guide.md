# Metagenomics Analysis

## Module overview

This module introduces participants to metagenomics data analysis, its applications in genomics and infectious disease surveillance, and the computational skills required for genomic data analysis.

## Training resources
- `data/` – Practical datasets
- `scripts/` – Commands and supporting scripts
- `envs/` – Software environment configuration

## Trainers

| Names      | Email         | 
| ------------- |:-------------:|
| Richard Nyamota | RNyamota@kemri-wellcome.org |
| Sammy Nyongesa    | SNyongesa@kemri-wellcome.org     |
| Dorcas Okanda     | DOkanda@kemri-wellcome.org     |

# Setup and Analysis

Follow the steps in order. All commands are typed in the server terminal.

## Before you start

You need:

- A login to the server
- `git` and Miniforge (which provides `mamba` and `conda`)

## Step 1: Download the training materials

Log in to the server, then run:

```bash
pwd

ls -lah
```

Download the training materials from GitHub into your home directory:

```bash
git -c http.curloptResolve="github.com:443:20.87.245.0" \
clone --depth 1 --filter=blob:none --sparse \
https://github.com/kwtrp-peo/ViGOR_Bioinformatics_training_materials.git
```
Navigate into the downloaded Git directoty
```bash
cd ViGOR_Bioinformatics_training_materials
```
 Select and download the metagenomics sub-directory
```bash
git sparse-checkout set metagenomics
```

This downloads only the `metagenomics` folder (and the files at the top level of the repository).

Confirm the metagenomics directory was downloaded successfully, then move into it:

```bash
ls -lah metagenomics
cd metagenomics
```

This is your **project folder**:

```text
~/ViGOR_Bioinformatics_training_materials/metagenomics
```

## Step 2: Create the software environment

You only need to create the environment once.

Check the available mamba or conda options and update the env_prep script appropriately

```bash
 ls ~/miniforge3/bin/mamba ~/miniconda3/bin/conda ~/mambaforge/bin/mamba 2>/dev/null
```

```bash
bash scripts/env_prep.sh
```

Then activate it. Do this **every time you log in**:

```bash
mamba activate metagenomics
```

If `mamba` does not work, use `conda activate metagenomics`.

## Step 3: Update the Krona taxonomy database

With the environment active, check that Krona is installed, then update it's taxonomy database

```bash
which ktImportText
```

Run the command below to update the krona taxonomy database
```bash
ktUpdateTaxonomy.sh
```
The first command should print a file path. The update may take a while.

## Step 5: Check the tool versions

```bash
fastqc --version
fastp --version
kraken2 --version
bracken -v
multiqc --version
```

Write down the versions. You will need them when reporting your methods.
## Step 6: Explore the data
List the samples available 
```bash
ls -lsah data/raw/
```

You can check the number of reads in each file and their respective lengths
```bash
seqkit stats data/raw/*.fastq.gz
```

## Step 7: Run the analysis

From the project folder:

```bash
cd ~/ViGOR_Bioinformatics_training_materials/metagenomics
```

Run the scripts in this order. Wait for the first to finish before starting the second.
For those running it on the hpc use the command


This will perform data QC and trimming
```bash
sbatch scripts/data_prep.sh
```

How many reads remain after filtering and trimming

```bash
seqkit stats results/qc/trimmed/*.fastq.gz
```

To generate a quick summmary of the phred scores
```bash
seqkit stats -a -T results/qc/trimmed/*.fastq.gz > results/qc/trimmed_stats.tsv
```
-a adds the extra columns, including Q20(%) and Q30(%), which are the percentage of bases at or above Phred 20 and 30.

-T gives tab-separated output, which you can read into R.


Quick overview of the object created in the command above
```bash
cat results/qc/trimmed_stats.tsv
```

This will perform taxonomic classification on the trimmed reads
```bash
sbatch scripts/classify.sh
```

For those running it on the local machine or PCs use the commands

```bash
bash scripts/data_prep.sh
```

```bash
bash scripts/classify.sh
```
## Note
If running the scripts from an account different from the vigor_trainees HPC account or your own PC, update the respective input path, output paths and the path to the respective reference kraken database

For the data_prep.sh script update the paths below
```bash
# Settings
INPUT="/home/vigor_trainees/$USER/ViGOR_Bioinformatics_training_materials/metagenomics/data/raw"
OUTPUT="/home/vigor_trainees/$USER/ViGOR_Bioinformatics_training_materials/metagenomics/results/qc"
```
```bash
# Settings
INPUT="/path to your home directory/ViGOR_Bioinformatics_training_materials/metagenomics/data/raw"
OUTPUT="/path to your home directory/$USER/ViGOR_Bioinformatics_training_materials/metagenomics/results/qc"
```

For the classify.sh script update the paths below
```bash
# Settings
INPUT="/home/vigor_trainees/$USER/ViGOR_Bioinformatics_training_materials/metagenomics/results/qc/trimmed"
OUTPUT="/home/vigor_trainees/$USER/ViGOR_Bioinformatics_training_materials/metagenomics/results"
DATABASE="/home/vigor_trainees/minikraken2_v2_8GB_201904_UPDATE"
```
Your customs script can be updated to your respective home directory
```bash
INPUT="/path to your home directory/ViGOR_Bioinformatics_training_materials/metagenomics/results/qc/trimmed"
OUTPUT="/path to your home directory/ViGOR_Bioinformatics_training_materials/metagenomics/results"
DATABASE="/path to your home database/minikraken2_v2_8GB_201904_UPDATE"
```

Also update the respective output paths below within the classify.sh script 
```bash
# Names for the output files
    CLASSIFICATION="/home/vigor_trainees/$USER/ViGOR_Bioinformatics_training_materials/metagenomics/results/kraken2/classifications/${SAMPLE}.kraken"
    REPORT="/home/vigor_trainees/$USER/ViGOR_Bioinformatics_training_materials/metagenomics/results/kraken2/reports/${SAMPLE}.report"
    ABUNDANCE="/home/vigor_trainees/$USER/ViGOR_Bioinformatics_training_materials/metagenomics/results/bracken/${SAMPLE}.bracken"
    KRONA_INPUT="/home/vigor_trainees/$USER/ViGOR_Bioinformatics_training_materials/metagenomics/results/krona/${SAMPLE}.krona_input.tsv"
    KRONA_CHART="/home/vigor_trainees/$USER/ViGOR_Bioinformatics_training_materials/metagenomics/results/krona/${SAMPLE}.krona.html"

```
Update the above lines to reflect the paths within your system
```bash
    CLASSIFICATION="/path to your home directory/ViGOR_Bioinformatics_training_materials/metagenomics/results/kraken2/classifications/${SAMPLE}.kraken"
    REPORT="/path to your home directory/ViGOR_Bioinformatics_training_materials/metagenomics/results/kraken2/reports/${SAMPLE}.report"
    ABUNDANCE="/path to your home directory/ViGOR_Bioinformatics_training_materials/metagenomics/results/bracken/${SAMPLE}.bracken"
    KRONA_INPUT="/path to your home directory/ViGOR_Bioinformatics_training_materials/metagenomics/results/krona/${SAMPLE}.krona_input.tsv"
    KRONA_CHART="/path to your home directory/ViGOR_Bioinformatics_training_materials/metagenomics/results/krona/${SAMPLE}.krona.html"
```



