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

## Step 2: Get the Kraken 2 database

Choose **one** option.

### Option A: Use the shared copy within the HPC (no download)

The database is in the shared databases directory:

```bash
ls -lah /path/to/shared/databases/minikraken
```

> Replace `/path/to/shared/databases/minikraken` with the provided path to access the database within the HPC.

### Option B: Download your own copy

Run these from the project folder:

```bash
cd ~/ViGOR_Bioinformatics_training_materials/metagenomics
```
make the directory in which you are going to download your compressed prebuilt reference databases

```bash
mkdir -p databases/kraken2_standard_08_20261022
```
Navigate into the directory
```bash
cd databases/kraken2_standard_08_20261022
```
Download the prebuilt reference database files
```bash
wget https://genome-idx.s3.amazonaws.com/kraken/k2_standard_08_GB_20261022.tar.gz
```
Unzip the compressed files
```bash
tar -xzf k2_standard_08_GB_20261022.tar.gz
```
List the contents of the decompressed files 

```bash
ls -lah
```

You should see files ending in `.k2d` and `.kmer_distrib`.

> **Important:** make sure the database path in the classification script points to the database you chose.

```bash
cd ../..
```
## Step 3: Create the software environment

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

## Step 4: Update the Krona taxonomy database

With the environment active, check that Krona is installed, then update it:

```bash
which ktImportText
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

## Step 6: Run the analysis

Go to the project folder:

```bash
cd ~/ViGOR_Bioinformatics_training_materials/metagenomics
```

Run the scripts in this order. Wait for the first to finish before starting the second.

```bash
bash scripts/data_prep.sh
bash scripts/classify.sh
```
