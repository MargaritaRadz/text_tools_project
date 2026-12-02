#!/usr/bin/env bash
set -e
mkdir -p data
curl -L -o dataset.zip https://www.kaggle.com/api/v1/datasets/download/suchintikasarkar/sentiment-analysis-for-mental-health
unzip -o dataset.zip
mv "Combined Data.csv" data/00_mental_health.csv
rm dataset.zip
