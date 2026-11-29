#!/usr/bin/env bash

# create or replace final file with headers
printf 'index\tstatement\tstatus\n' > data/three_labels_clean.tsv

# remove pre-existing tabs | parse and filter into TSV | save
tr '\t' ' ' < data/mental_health.csv |
LC_ALL=C sed -nE $'s/^([0-9]+),(.+),(Anxiety|Depression|Normal)$/\\1\t\\2\t\\3/p' |
tr -d '"' >> data/three_labels_clean.tsv
