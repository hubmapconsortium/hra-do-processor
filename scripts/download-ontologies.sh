#!/bin/bash
set -euo pipefail
IFS=$'\n\t'

OBO_BASE_URL="http://purl.obolibrary.org/obo"
# SemSQL databases moved off the retired bbop-sqlite S3 bucket to this CDN
SEMSQL_BASE_URL="${SEMSQL_SQLITE_URL_BASE:-https://semanticsql.berkeleybop.io}"
FMA_BASE_URL="http://sig.biostr.washington.edu/share/downloads/fma/release/latest"

DIR="${0%/*}"
ROOT_DIR="$DIR/.."
MIRROR_DIR="$ROOT_DIR/mirrors"

echo "Cleaning directory..."
rm -rf $MIRROR_DIR/*.*
# Leftovers from the old FMA zip release
rm -rf "$MIRROR_DIR/LICENSE" "$MIRROR_DIR/docs" "$MIRROR_DIR/puns"

echo "Downloading the latest UBERON ontology..."
curl -fL "$OBO_BASE_URL/uberon/uberon.owl" \
     --create-dirs -o "$MIRROR_DIR/uberon.owl" \
     --retry 4 \
     --max-time 600 && \
robot convert -i "$MIRROR_DIR/uberon.owl" \
     --format owl \
     -o "$MIRROR_DIR/uberon.owl"

echo "Downloading the latest UBERON Sqlite database..."
curl -fL "$SEMSQL_BASE_URL/uberon.db.gz" \
     --create-dirs -o "$MIRROR_DIR/uberon.db.gz" \
     --retry 4 \
     --max-time 600 && \
gunzip -f "$MIRROR_DIR/uberon.db.gz"

echo "Downloading the latest FMA ontology..."
curl -fL "$FMA_BASE_URL/fma.owl" \
     --create-dirs -o "$MIRROR_DIR/fma.owl" \
     --retry 4 \
     --max-time 600 && \
robot convert -i "$MIRROR_DIR/fma.owl" \
     --format owl \
     -o "$MIRROR_DIR/fma.owl"

echo "Downloading the latest CL ontology..."
curl -fL "$OBO_BASE_URL/cl/cl-base.owl" \
     --create-dirs -o "$MIRROR_DIR/cl-base.owl" \
     --retry 4 \
     --max-time 600 && \
robot convert -i "$MIRROR_DIR/cl-base.owl" \
     --format owl \
     -o "$MIRROR_DIR/cl-base.owl"

echo "Downloading the latest PCL ontology..."
curl -fL "$OBO_BASE_URL/pcl/pcl-base.owl" \
     --create-dirs -o "$MIRROR_DIR/pcl-base.owl" \
     --retry 4 \
     --max-time 600 && \
robot convert -i "$MIRROR_DIR/pcl-base.owl" \
     --format owl \
     -o "$MIRROR_DIR/pcl-base.owl"

echo "Merging CL and PCL ontologies to create a full CL ontology..."
robot merge --input "$MIRROR_DIR/cl-base.owl" --input "$MIRROR_DIR/pcl-base.owl" -o "$MIRROR_DIR/cl.owl"

echo "Downloading the latest LHMA ontology..."
curl -fL "https://data.bioontology.org/ontologies/LUNGMAP_H_CELL/submissions/6/download?apikey=8b5b7825-538d-40e0-9e9e-5ab9274a9aeb" \
     --create-dirs -o "$MIRROR_DIR/LMHA_20190728_Cell.owl" \
     --retry 4 \
     --max-time 600 && \
mv "$MIRROR_DIR/LMHA_20190728_Cell.owl" "$MIRROR_DIR/lmha.owl" && \
robot convert -i "$MIRROR_DIR/lmha.owl" \
     --format owl \
     -o "$MIRROR_DIR/lmha.owl"

echo "Downloading the latest HGNC ontology..."
curl -fL "https://github.com/musen-lab/hgnc2owl/raw/main/hgnc.owl.gz" \
     --create-dirs -o "$MIRROR_DIR/hgnc.owl.gz" \
     --retry 4 \
     --max-time 600 && \
gunzip -f "$MIRROR_DIR/hgnc.owl.gz" && \
robot convert -i "$MIRROR_DIR/hgnc.owl" \
     --format owl \
     -o "$MIRROR_DIR/hgnc.owl"

echo "Downloading the latest MGI marker list and building the MGI gene ontology..."
curl -fL "https://www.informatics.jax.org/downloads/reports/MRK_List2.rpt" \
     --create-dirs -o "$MIRROR_DIR/MRK_List2.rpt" \
     --retry 4 \
     --max-time 600 && \
node "$DIR/mgi2owl.js" "$MIRROR_DIR/MRK_List2.rpt" "$MIRROR_DIR/mgi.ttl" && \
robot convert -i "$MIRROR_DIR/mgi.ttl" \
     --format owl \
     -o "$MIRROR_DIR/mgi.owl" && \
rm -f "$MIRROR_DIR/MRK_List2.rpt" "$MIRROR_DIR/mgi.ttl"

echo "Downloading the latest RO ontology..."
curl -fL "$OBO_BASE_URL/ro/core.owl" \
     --create-dirs -o "$MIRROR_DIR/ro.owl" \
     --retry 4 \
     --max-time 600 && \
robot convert -i "$MIRROR_DIR/ro.owl" \
     --format owl \
     -o "$MIRROR_DIR/ro.owl"

echo "Downloading the latest GO ontology..."
curl -fL "$OBO_BASE_URL/go.owl" \
     --create-dirs -o "$MIRROR_DIR/go.owl" \
     --retry 4 \
     --max-time 600 && \
robot convert -i "$MIRROR_DIR/go.owl" \
     --format owl \
     -o "$MIRROR_DIR/go.owl"
