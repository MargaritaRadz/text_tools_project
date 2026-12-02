#!/usr/bin/env bash
set -e

# word lists, one item per line
abs_list=markers/absolutist.txt   # 19 words (Al-Mosaiwi & Johnstone, 2018)
low_list=markers/lowcert.txt      # 22 items (Robertson et al., 2023), bigrams written as i_think

# absolutist words joined into one sed pattern: absolutely|all|always|...
abs=$(paste -sd '|' "$abs_list")

printf 'status\tmarker_list\tmarker\thit_count\tpct_of_class_words\n' > data/02_basic_measures_word.tsv
printf 'status\ttotal_words\tabsolutist_count\tuncertainty_count\tabsolutist_pct\tuncertainty_pct\n' > data/02_basic_measures_class.tsv

# glue excluded phrases into one token: hi_all, all_the_best, not_always, almost_all
# glue uncertainty bigrams: i_think, not_sure, what_if ("i just think" -> "just i_think")
tail -n +2 data/01_three_labels_clean.tsv |
sed -E \
  -e 's/[[:<:]](hi|hey|hello|thanks|thank you) (all|everyone)[[:>:]]/\1_\2/g' \
  -e 's/[[:<:]]all the best[[:>:]]/all_the_best/g' \
  -e 's/[[:<:]](not|cannot|no|hardly|almost|nearly|practically|virtually) ('"$abs"')[[:>:]]/\1_\2/g' \
  -e 's/[[:<:]]i (just|really|still|also) think[[:>:]]/\1 i_think/g' \
  -e 's/[[:<:]]i (think|guess|suppose|doubt)[[:>:]]/i_\1/g' \
  -e 's/[[:<:]]not (sure|certain)[[:>:]]/not_\1/g' \
  -e 's/[[:<:]]what if[[:>:]]/what_if/g' > data/ready_basic_measures.tsv

# share of all words: hits / words * 100
pct() {
  local hits=$1 words=$2
  echo "scale=6; $hits * 100 / $words" | bc
}

# one row per word found: status, list, word, count, pct
# one word per line | keep list words only | add a TOTAL line after each hit | count each word
count() {
  local text=$1 words=$2 status=$3 list=$4 list_file=$5
  tr ' ' '\n' < "$text" |
  grep -xFf "$list_file" |
  sed 'p; s/.*/TOTAL/' |
  sort | uniq -c |
  while read -r n word; do
    printf '%s\t%s\t%s\t%d\t%.3f\n' "$status" "$list" "$word" "$n" "$(pct "$n" "$words")"
  done
}

# per class: its posts | its word count (each _ joins two words, so it counts as one more)
for status in $(cut -f3 data/ready_basic_measures.tsv | sort -u); do
  grep $'\t'"$status"'$' data/ready_basic_measures.tsv | cut -f2 > data/class.txt
  words=$(( $(wc -w < data/class.txt) + $(tr -cd '_' < data/class.txt | wc -c) ))

  count data/class.txt "$words" "$status" absolutist  "$abs_list"
  count data/class.txt "$words" "$status" uncertainty "$low_list"

  # one summary row per class: all hits of each list
  abs_n=$(tr ' ' '\n' < data/class.txt | grep -cxFf "$abs_list")
  low_n=$(tr ' ' '\n' < data/class.txt | grep -cxFf "$low_list")
  printf '%s\t%d\t%d\t%d\t%.3f\t%.3f\n' "$status" "$words" "$abs_n" "$low_n" \
    "$(pct "$abs_n" "$words")" "$(pct "$low_n" "$words")" >> data/02_basic_measures_class.tsv
done |
sort -t $'\t' -k1,1 -k2,2 -k4,4nr >> data/02_basic_measures_word.tsv

rm data/ready_basic_measures.tsv data/class.txt
