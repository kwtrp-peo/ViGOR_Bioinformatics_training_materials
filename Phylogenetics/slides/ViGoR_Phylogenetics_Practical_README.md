---
output:
  html_document: default
  pdf_document: default
---
# Introduction to Phylogenetics

## ViGoR Bioinformatics Training


**Training date:** 10 December 2026

This practical introduces the main steps in a viral phylogenetics
workflow: obtaining sequence data, assessing and aligning sequences,
inferring a phylogenetic tree, visualising the tree, assessing temporal
signal, and estimating a time-resolved phylogeny.

------------------------------------------------------------------------

## Learning objectives

By the end of this practical, participants should be able to:

1.  Retrieve viral genome sequences and associated metadata from public
    sequence databases.
    
2.  Clean sequences and metadata files generated from biological databases.

3.  Generate and inspect a multiple sequence alignment (MSA).

4.  Infer a maximum-likelihood (ML) phylogenetic tree.

5.  Visualise and interpret a phylogenetic tree using a graphical user interface such as PearTree

6.  Assess temporal signal using root-to-tip divergence.

7.  Generate and interpret a time-scaled phylogeny.

## Workflow overview

``` text
Sequence retrieval
       |
       v
Sequence QC and filtering
       |
       v
Multiple sequence alignment (MAFFT)
       |
       v
Maximum-likelihood tree (IQ-TREE 2)
       |
       v
Time-resolved phylogeny (TreeTime)
```

------------------------------------------------------------------------

## 1. Set up your working environment

### 1.1 Project directory

We will begin by retrieving files present in the phylogenetics folder from the github repository

```text 

git clone https://github.com/kwtrp-peo/ViGOR_Bioinformatics_training_materials.git

```

The measles sequence data and associated metadata has already been downloaded and readily available in the data folder. \
We will save our subsequent output in the results folder.


Directory structure:

``` text
Phylogenetics/
├── data/
│   ├── measles.raw.fasta
│   └── measles.metadata.tsv
├── results/
└── scripts/
├── slides/
└── environment/

```

### Setting up environment 

- Check your current directory using the ```pwd```

- Set up the environment by running the following command  and make the results 
directory


```text
cd ViGOR_Bioinformatics_training_materials/Phylogenetics/
bash scripts/env_setup.sh 
mkdir results 
```


The following software will be installed and will be used for the following purpose:

  Software              Purpose
  --------------------- -------------------------------------------
  MAFFT                 Multiple sequence alignment
  IQ-TREE 3             Maximum-likelihood phylogenetic inference
  TreeTime              Time-scaled phylogenetic analysis

You can check that the following command-line programs are available:

``` bash
mafft --version
iqtree3 --version
treetime --help
```


------------------------------------------------------------------------

## 2. Retrieve measles virus sequences

### 2.1 Data sources

Potential sources of viral genome sequences include:

-   [NCBI Virus / GenBank](https://www.ncbi.nlm.nih.gov/labs/virus/)
-   [Pathoplexus](https://pathoplexus.org/)
-   [GISAID](https://gisaid.org/)

Access conditions and data-use requirements differ between repositories.
Check the applicable terms before downloading, sharing, or
redistributing sequences.


For this exercise, use the following example criteria:

-   Virus: measles virus
-   Genome length: greater than 15,000 nucleotides
-   Collection period: 2016--2026
-   Include collection date and geographic location where available
-   Prefer sequences with high genome completeness and reliable metadata

Measles virus has a genome of approximately 15.9 kb. The length
threshold helps exclude short or partial sequences, but length alone
does not establish sequence quality or completeness.


Download the selected sequences in FASTA format and the corresponding
metadata in TSV or CSV format.

Save them as:

``` text
data/measles.raw.fasta
data/measles.metadata.tsv
```

**Important:** Sequence identifiers in the FASTA file must match the
corresponding identifiers in the metadata table. Keep a copy of the
original downloaded files unchanged.

### 2.2 Inspect the metadata

The metadata table should contain, at minimum, an identifier and
collection date. Geographic location and genotype are useful additional
fields.

Example:

  strain       date         location   
  ------------ ------------ ---------- 
  PP_003R85W.1  2025-03-08  USA
  PP_003R9BH.1  2025-05-12  Netherlands
  PP_003R9CF.1  2025-05-05  Netherlands   

Check the column names and date format before proceeding.


------------------------------------------------------------------------

## 3. Multiple sequence alignment using MAFFT

### 3.1 What is a multiple sequence alignment?

A multiple sequence alignment arranges homologous nucleotide positions
across sequences. Gaps are introduced where necessary to account for
insertions and deletions.

An alignment allows us to compare sequences at corresponding genomic
positions and identify nucleotide differences that may inform
evolutionary relationships.

### 3.2 Run MAFFT

For a collection of closely related measles virus genomes, use:

``` bash
mafft --auto  \
  data/measles.raw.fasta \
  > results/measles.aligned.fasta
```

The output is a multiple sequence alignment in FASTA format.

### 3.3 Inspect the alignment


Open the alignment in an appropriate alignment viewer, such as AliView
or online graphical user viewer, to inspect:

-   Whether sequences are aligned across homologous positions.
-   The number and distribution of gaps.
-   Regions with many ambiguous bases.
-   Sequences that appear unusually short or divergent.

We will use the graphical user seavlion available at

```text
https://artic-network.github.io/sealion/
```

But first we want to transfer the multiple sequence alignment from the HPC 
to the local machine using the following steps. 

------------------------------------------------------------------------

## 5. Maximum-likelihood phylogenetic inference using IQ-TREE 2

### 5.1 What is a phylogenetic tree?

A phylogenetic tree is a hypothesis about the evolutionary relationships
among organisms or sequences.

-   **Tips (leaves):** the sampled sequences.
-   **Branches:** evolutionary lineages.
-   **Nodes:** inferred common ancestors or branching points.
-   **Branch lengths:** estimated amount of evolutionary change, when
    the tree is scaled by genetic distance.
-   **Clades:** groups consisting of an ancestor and its descendants.

A phylogenetic tree does not automatically show direct transmission.
Closely related sequences may share a recent common ancestor, but
additional epidemiological information is needed to investigate
transmission.

### 5.2 What is maximum likelihood?

Maximum-likelihood (ML) inference evaluates alternative tree topologies
under a model of sequence evolution and identifies the tree that makes
the observed alignment most likely under that model.

IQ-TREE can select an appropriate substitution model and estimate branch
support.

### 5.3 Construct the ML tree

Run:

``` bash
iqtree2 \
  -s results/measles.aligned.fasta \
  -m GTR \
  --prefix results/measles_ML
```

Explanation:

  Option          Meaning
  --------------- -------------------------------------------------------
  `-s`            Input alignment
  `-m GTR`        ModelFinder selects an appropriate substitution model
  `--prefix`      Prefix for output files

### 5.4 Identify the output files

The main output files include:

  File                    Description
  ----------------------- ------------------------------------
  `measles_ML.treefile`   Inferred maximum-likelihood tree
  `measles_ML.iqtree`     Detailed analysis report
  `measles_ML.log`        Run log
  `measles_ML.contree`    Consensus tree with branch support



###  5.5 Interpreting branch support

We did not run the tree with bootstrap support and we also pre-selected a model
for faster visualization of the tree. The ideal scenario would be to let the iqtree 
select the most suitable model based on your alignment and run with 1000 bootsrap support. 

Bootstrap and SH-aLRT values provide measures of support for branches
under their respective procedures. They are not probabilities that a
particular transmission event occurred.

As a general guide, higher support indicates stronger support for a
grouping under the analysis, but interpretation should consider the
dataset, model, and sampling.

The next step is to visualize the tree using a graphical user interface 
such as Peartree  from the link below. 

We will copy the .treefile that contains the tree saved in newick format 
and the metadata files to annotate the tree based on its locations. 

```text
https://peartree.live

```

**Discussion questions**

1. What can we say about the clustering patterns of samples from different countries?
2. Do all samples from the same country share the same ancestor ?

------------------------------------------------------------------------


## 6. What is temporal signal?

If a virus accumulates genetic changes over time, sequences collected at
later dates may tend to have greater genetic divergence from the
inferred root of the tree.

Root-to-tip analysis compares the genetic distance from the root to each
tip with the sampling date of that sequence.

A positive relationship can indicate temporal signal, but it does not by
itself prove that the data are suitable for molecular-clock dating.


Interpret the scatter plot and correlation together. Investigate
outliers and consider whether uneven sampling, lineage structure,
recombination, or an unsuitable root could affect the result.

We will import our generated maximum likelihood file together with the 
metadata file containing dates and attempt to investigate the presence of a temporal 
signal in the samples. 

**Discussion questions**

1.  What does a positive slope suggest?
2.  What could a weak relationship between sampling date and root-to-tip
    distance mean?
3.  Why should the root and sampling dates be checked carefully?
4.  Does a positive correlation alone validate a molecular clock?

------------------------------------------------------------------------

## 7. Generate a time-resolved phylogeny using TreeTime

### 7.1 What is a time-resolved phylogeny?

A time-resolved phylogeny uses sampling dates and an evolutionary-rate
model to estimate the timing of ancestral nodes. Unlike a conventional
genetic-distance tree, its branch lengths are expressed in time.

The quality of the estimates depends on the temporal signal, sequence
quality, sampling dates, tree topology, and clock model.

### 7.2 Prepare the date file

 A tab-delimited file named `data/measles.metadata.tsv` is already available:

``` text
  strain       date         location   
  ------------ ------------ ---------- 
  PP_003R85W.1  2025-03-08  USA
  PP_003R9BH.1  2025-05-12  Netherlands
  PP_003R9CF.1  2025-05-05  Netherlands   
```

The `strain` values must match the sequence identifiers in the alignment
and tree. Use the actual collection dates from your dataset.

### 7.3 Run TreeTime

A basic example is:

``` bash
treetime \
  --tree results/measles_ML.treefile \
  --aln results/measles_aligned.fasta \
  --dates data/measles.metadata.tsv \
  --outdir results/treetime
```

Check the command-line help for your installed TreeTime version:

``` bash
treetime --help
```

TreeTime options and recommended settings can vary by version and
analysis objective. Do not add a fixed clock rate unless it is supported
by prior knowledge or a justified estimate from your dataset.

### 7.4 Inspect the results

Review the output directory and identify the dated tree and accompanying
report or diagnostic files produced by your TreeTime version.

Visualise the resulting time tree using an appropriate tree viewer or
import it into R for further plotting.

### 7.5 Interpret the time tree

Consider:

-   Estimated dates of internal nodes.
-   The timing and structure of major clades.
-   Whether sequences from different locations cluster together.
-   Whether inferred ancestral dates are consistent with the sampling
    dates.
-   Uncertainty around node-date estimates.

**Caution:** Estimated ancestral dates are model-based estimates, not
directly observed dates of transmission or introduction.

------------------------------------------------------------------------

# 8. Practical interpretation exercise

Use your final phylogenetic and time-resolved trees to answer the
following:

1.  How many distinct major clades can you identify?
2.  Are sequences from the same country grouped together or distributed
    across the tree?
3.  Do sequences collected in the same year form a single cluster?
4.  Which nodes have strong or weak branch support?
5.  Does the root-to-tip plot show evidence of temporal signal?
6.  What are the estimated dates of the most recent common ancestors of
    selected clades?
7.  What additional epidemiological information would help distinguish
    separate introductions from ongoing local transmission?

Support each interpretation with evidence from the tree, metadata, and
analysis outputs. Avoid treating phylogenetic clustering alone as proof
of direct transmission.


------------------------------------------------------------------------


## 9. Visualise the phylogenetic tree in R

### 9.1 Install and load packages

Run the following in R:

``` r
# clear working environment 
rm(list=ls())


# check if BiocManager is installed 
if(!require("BiocManager", quietly = T)) {install.packages("Biocmanager")}
if(!require("remotes", quietly = T)) {install.packages("remote")}


# List packages 
all_packages <- c("tidyverse", "cowplot", "ape", 
                  "phytools", "readxl", "reticulate", 
                  "colorspace", "diagram", "magick", "patchwork", "phangorn")

# Loop through each package
for (pkg in all_packages) {
  # Install only if the package is not installed
  if (!pkg %in% installed.packages()) {
    install.packages(pkg)
  }
}

# install packages from github
BiocManager::install("YuLab-SMU/treedataverse", ask = FALSE, force = T)


# load packages 
require(tidyverse)
require(treedataverse)
require(ape)
require(phangorn)

# Assign colors to be used to generate the annotate the metdata in the tree
cols <- c("olivedrab", "salmon", "gold3", "midnightblue", "firebrick", 
          "orange", "thistle4")


# load time resolved tree generated using timetree 
measles_timetree <-  read.nexus("results/measles_Ml.treefile")

# load metadata associated with the tree 
measles_metadata <-  read_tsv("data/measles.metadata.tsv")

# push the tree back based on the most recent sampling date
most_recent_sampling_date <- measles_metadata %>%
  filter(!strain %in% dropped_tips) %>%
  select(date) %>%
  arrange(desc(date)) %>%
  slice(1) %>%
  pull()


# plot the tree
p <- ggtree(measles_timetree, color="grey70", 
       as.Date = T, mrsd = most_recent_sampling_date) %<+% measles_metadata +
  theme_tree2() +
  geom_tippoint(aes(color=location)) +
  geom_color_manual(values=cols)

p
```

If your metadata identifier column has a different name, rename it or
adapt the code. Check for unmatched identifiers before interpreting the
annotated tree.

### 9.5 Interpret the tree

Look for:

-   Clusters of closely related sequences.
-   Geographic mixing or geographic clustering.
-   Sequences collected in different years that appear in the same
    clade.
-   Long branches that may indicate greater genetic divergence.
-   The support values associated with important nodes.

**Important:** A phylogenetic tree represents inferred evolutionary
relationships. Geographic or temporal clustering can suggest patterns of
viral spread, but does not independently establish where or when
transmission occurred.


------------------------------------------------------------------------


# 10. Key take-home messages

-   Sequence quality and accurate metadata are essential for reliable
    phylogenetic analysis.
-   Multiple sequence alignment places homologous genomic positions into
    correspondence.
-   Maximum-likelihood inference estimates the tree that best explains
    the observed sequence data under a specified evolutionary model.
-   Branch lengths in a genetic-distance tree represent estimated
    evolutionary change, not elapsed time.
-   Branch support indicates the strength of support for a grouping
    under a particular procedure.
-   Root-to-tip analysis can help assess temporal signal.
-   Time-resolved phylogenies estimate the timing of ancestral nodes
    using sampling dates and evolutionary models.
-   Phylogenetic results should be interpreted alongside epidemiological
    and contextual information.
    

## Further resources

-   [NCBI Virus](https://www.ncbi.nlm.nih.gov/labs/virus/)
-   [Pathoplexus](https://pathoplexus.org/)
-   [GISAID](https://gisaid.org/)
-   [MAFFT documentation](https://mafft.cbrc.jp/alignment/software/)
-   [IQ-TREE documentation](https://iqtree.github.io/)
-   [ggtree documentation](https://yulab-smu.top/treedata-book/)
-   [TreeTime documentation](https://treetime.readthedocs.io/)


------------------------------------------------------------------------


*ViGoR Bioinformatics Training --- Introduction to Phylogenetics*
