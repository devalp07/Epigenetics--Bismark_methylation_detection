#!/bin/bash

echo "🚀 Starting Bismark Pipeline..."

# File names (IMPORTANT FIX)
R1=data/ERR10025089_1.fastq
R2=data/ERR10025089_2.fastq
GENOME=data/genome.fa

# Check files
[ -f "$GENOME" ] || { echo "❌ genome.fa missing"; exit 1; }
[ -f "$R1" ] || { echo "❌ read1 missing"; exit 1; }
[ -f "$R2" ] || { echo "❌ read2 missing"; exit 1; }

# Step 1: Genome preparation
echo "📌 Genome preparation"
bismark_genome_preparation data/

# Step 2: Alignment
echo "📌 Alignment"
bismark data/ \
    -1 $R1 \
    -2 $R2 \
    -o results/

# Step 3: Deduplication
echo "📌 Deduplication"
deduplicate_bismark -p results/*_bismark_bt2_pe.bam

# Step 4: Methylation extraction
echo "📌 Methylation Extraction"
bismark_methylation_extractor \
    -p \
    --bedGraph \
    --gzip \
    results/*deduplicated.bam

# Step 5: Report
echo "📌 Generating report"
cd results/

bismark2report --alignment_report *_report.txt

echo "✅ Pipeline completed!"