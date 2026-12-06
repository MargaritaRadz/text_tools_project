#!/usr/bin/env bash
# Counts absolutist and uncertainty words in each class (anxiety, depression, normal).
# Writes two tables:
#   data/02_basic_measures_class.tsv  one row per class: total hits of each word list
#   data/02_basic_measures_word.tsv   one row per word: how often each single word appears
set -e   # stop the script at the first command that fails

# ---------- files ----------
input=data/01_three_labels_clean.tsv          # columns: index, statement, status
abs_list=markers/absolutist.txt               # 19 words (Al-Mosaiwi & Johnstone, 2018)
low_list=markers/lowcert.txt                  # 22 items (Robertson et al., 2023), bigrams written as i_think
word_table=data/02_basic_measures_word.tsv
class_table=data/02_basic_measures_class.tsv
glued_posts=data/tmp_glued_posts.tsv          # temporary: posts after step 2
class_words=data/tmp_class_words.txt          # temporary: one class's words, one per line

# ---------- step 1: write the table headers ----------
printf 'status\tmarker_list\tmarker\thit_count\tpct_of_class_words\n' > "$word_table"
printf 'status\ttotal_words\tabsolutist_count\tuncertainty_count\tabsolutist_pct\tuncertainty_pct\n' > "$class_table"

# ---------- step 2: glue phrases into single words ----------
# Some phrases must be counted as one word, so we join them with _ :
#   "hi all" -> hi_all, "not always" -> not_always   (so "all"/"always" are NOT counted as absolutist)
#   "i think" -> i_think, "not sure" -> not_sure     (so they ARE counted as uncertainty)
# [[:<:]] and [[:>:]] mean "start of word" and "end of word" (Mac sed only; Linux uses \b)

# all absolutist words in one pattern: absolutely|all|always|...
abs_pattern=$(paste -sd '|' "$abs_list")

tail -n +2 "$input" |    # skip the header line
sed -E \
  -e 's/[[:<:]](hi|hey|hello|thanks|thank you) (all|everyone)[[:>:]]/\1_\2/g' \
  -e 's/[[:<:]]all the best[[:>:]]/all_the_best/g' \
  -e "s/[[:<:]](not|cannot|no|hardly|almost|nearly|practically|virtually) ($abs_pattern)[[:>:]]/\1_\2/g" \
  -e 's/[[:<:]]i (just|really|still|also) think[[:>:]]/\1 i_think/g' \
  -e 's/[[:<:]]i (think|guess|suppose|doubt)[[:>:]]/i_\1/g' \
  -e 's/[[:<:]]not (sure|certain)[[:>:]]/not_\1/g' \
  -e 's/[[:<:]]what if[[:>:]]/what_if/g' \
  > "$glued_posts"
# ("i just think" -> "just i_think", so the i_think rule can still find it)

# ---------- helper functions ----------

# Percentage of words: hits * 100 / total words.
# bc is a calculator; scale=6 keeps 6 decimals.
percent() {
  local hits=$1
  local total_words=$2
  echo "scale=6; $hits * 100 / $total_words" | bc
}

# Prints one table row for every list word that appears in the class.
# Example row: anxiety  absolutist  all  1967  0.352
count_each_word() {
  local words_file=$1      # one word per line
  local total_words=$2
  local status=$3          # anxiety / depression / normal
  local list_name=$4       # absolutist / uncertainty
  local list_file=$5

  # grep -x -F -f: keep lines that exactly match one of the words in list_file
  # sort | uniq -c: count how many times each word appears ("1967 all")
  # sort -k1,1nr -k2,2: most frequent first, ties in A-Z order
  grep -xFf "$list_file" "$words_file" |
  sort | uniq -c |
  sort -k1,1nr -k2,2 |
  while read -r hits word; do
    printf '%s\t%s\t%s\t%d\t%.3f\n' \
      "$status" "$list_name" "$word" "$hits" "$(percent "$hits" "$total_words")"
  done
}

# ---------- step 3: count words, one class at a time ----------
classes=$(cut -f3 "$glued_posts" | sort -u)   # anxiety depression normal
tab=$'\t'

for status in $classes; do

  # 3a. this class's posts, split into one word per line
  #     grep: lines that end with <tab>status | cut -f2: the statement column | tr: spaces -> new lines
  grep "${tab}${status}\$" "$glued_posts" | cut -f2 | tr ' ' '\n' > "$class_words"

  # 3b. total words in this class
  #     a glued word like i_think was 2 words, so add 1 for every _
  plain_count=$(wc -w < "$class_words")
  underscore_count=$(tr -cd '_' < "$class_words" | wc -c)
  total_words=$(( plain_count + underscore_count ))

  # 3c. one row per word -> word table
  count_each_word "$class_words" "$total_words" "$status" absolutist  "$abs_list" >> "$word_table"
  count_each_word "$class_words" "$total_words" "$status" uncertainty "$low_list" >> "$word_table"

  # 3d. all hits of each list together -> class table
  #     grep -c counts matching lines; "|| true" keeps the script going if there are 0 hits
  abs_hits=$(grep -cxFf "$abs_list" "$class_words" || true)
  low_hits=$(grep -cxFf "$low_list" "$class_words" || true)
  abs_pct=$(percent "$abs_hits" "$total_words")
  low_pct=$(percent "$low_hits" "$total_words")
  printf '%s\t%d\t%d\t%d\t%.3f\t%.3f\n' \
    "$status" "$total_words" "$abs_hits" "$low_hits" "$abs_pct" "$low_pct" >> "$class_table"

done

# ---------- step 4: delete temporary files ----------
rm "$glued_posts" "$class_words"
