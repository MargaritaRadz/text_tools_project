# text_tools_project

## Task
**Certainty in the Language of Mental-Health Posts: Depression vs. Anxiety vs. Normal**

Compare how often posts labeled Depression, Anxiety and Normal use
**absolutist words** (e.g., *always*, *never*) and **low-certainty expressions**
(e.g., *maybe*, *i think*), as a percentage of all words in each group.

Data: Kaggle, *Sentiment Analysis for Mental Health* (`suchintikasarkar/sentiment-analysis-for-mental-health`).

## Pipeline
Run in order from the project folder:

| Step | Script | What it does | Output |
|------|--------|--------------|--------|
| 0 | `00_fetch.sh` | Download and unzip the dataset | `data/00_mental_health.csv` |
| 1 | `01_clean.sh` | Fix multi-line posts, keep 3 labels, lowercase, remove URLs/mentions, expand *n't* to *not*, strip punctuation | `data/01_three_labels_clean.tsv` |
| 2 | `02_basic_measures.sh` | Join excluded phrases and bigrams (*not_always*, *i_think*), count marker words per label | `data/02_basic_measures_class.tsv`, `data/02_basic_measures_word.tsv` |

```bash
bash 00_fetch.sh && bash 01_clean.sh && bash 02_basic_measures.sh
```

## Word lists (`markers/`)
- `absolutist.txt`: 19 words (Al-Mosaiwi & Johnstone, 2018)
- `lowcert.txt`: 22 items (Robertson et al., 2023); bigrams written as `i_think`

## Requirements
bash, curl, unzip, sed, tr, grep, bc (macOS/BSD `sed` word boundaries `[[:<:]]` `[[:>:]]`).
`data/` is generated and not tracked in git.
