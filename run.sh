#!/usr/bin/env bash
# run the whole pipeline in order, stop at the first step that fails
set -e

# the scripts use relative paths, so work from the project folder
cd "$(dirname "$0")"

echo "Step 0: fetch"
bash 00_fetch.sh

echo "Step 1: clean"
bash 01_clean.sh

echo "Step 2: basic measures"
bash 02_basic_measures.sh

echo "Done, results are in data/"
