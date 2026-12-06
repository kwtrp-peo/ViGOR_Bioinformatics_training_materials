#!/usr/bin/bash

#path to the  fasta file
sequence=/home/kimani/Desktop/ViGOR_Bioinformatics_training_materials/Introduction/data/SCD11538.1.fasta

#counting the GC content
seq=$(grep -v "^>" "$sequence" | tr -d '\n')

gc=$(echo "$seq" | grep -o "[GC]" | wc -l)

total=${#seq}

awk -v gc="$gc" -v total="$total" 'BEGIN {
print "GC content:", (gc/total)*100 "%"
}'
