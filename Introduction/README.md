
# Introduction to Bioinformatics

## Module overview

This module introduces participants to bioinformatics, its applications in genomics and infectious disease surveillance, and the computational skills required for genomic data analysis.

## Training resources

- `slides/` – Training presentations
- `data/` – Practical datasets
- `scripts/` – Commands and supporting scripts
- `environment/` – Software environment configuration
- `references/` – Further reading and documentation

## Trainers

- Parceli Jepchichir  
- Purity Njenga  
- James Kimani  

## Practical instructions

### Installing Git 
copy the command below
```
sudo apt install git -y

```
clone the Github repo
```
git clone https://github.com/kwtrp-peo/ViGOR_Bioinformatics_training_materials.git

```
### Download fastq example sequences
install sra-toolkit
```
sudo apt install sra-toolkit

```
download sequences
```
nohup fasterq-dump --split-files SRR5350274 > fasterq.log 2>&1 &
nohup fasterq-dump --split-files SRR5019243 > fasterq1.log 2>&1 &
nohup fasterq-dump --split-files SRR5019252 > fasterq2.log 2>&1 &

```
