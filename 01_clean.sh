#!/usr/bin/env bash
set -e

# Problem: many posts contain line breaks inside the text. Example:
# 52248,"Burning sensation in right side of the face only Hi everyone.   \n <- break inside a post
# \n                                                                        <- break inside a post (empty line)
# I have been experiencing on and off burning sensation only in my right \n
# side of the face. I think that if it would be anxiety, it’s usually on \n
# both sides. Has anyone experienced something similar?",Anxiety\n          <- record end 
# 52249,,Anxiety\n                                                          <- record end 


# Solution:
#   ..\n..Anxiety\n123
#   ..\n..Anxiety~\n123
#   \n -> ' '
#   .. ..Anxiety~ 123
#   ~ -> \n
#   .. ..Anxiety\n
#	 123   <- " 123" on a new line now, *leading space*
#   ^' ' -> ''
#   .. ..Anxiety\n123


# all labels + header to help with newline cleanup
labels='Anxiety|Depression|Normal|Suicidal|Bipolar|Stress|Personality disorder|status'

# create or replace final file with headers
printf 'index\tstatement\tstatus\n' > data/01_three_labels_clean.tsv

# remove stray tabs, CRs and ~ | mark record ends with ~ | join all lines | turn markers into line ends
# | remove leading space | parse and filter into TSV | remove quotes
# | curly apostrophes to straight | lowercase | remove urls and @mentions | expand n't to not
# | punctuation to spaces | squeeze spaces | save
tr '\t\r~' '   ' < data/00_mental_health.csv |
sed -E 's/,('"$labels"')$/&~/' |
tr '\n' ' ' |
tr '~' '\n' |
sed 's/^ //' |
sed -nE 's/^([0-9]+),(.+),(Anxiety|Depression|Normal)$/\1\t\2\t\3/p' |
tr -d '"' |
sed -E "s/’|‘/'/g" |
tr '[:upper:]' '[:lower:]' |
sed -E 's/(https?:|www\.)[^[:space:]]*|@[a-z0-9_]+/ /g' |
# expand n't, nt and n t to not (negations look the same in all labels)
# [[:<:]] [[:>:]] this is mac version of word boundary, might not work on non-mac
sed -E \
  -e "s/[[:<:]]wo(n't|nt|n t)[[:>:]]/will not/g" \
  -e "s/[[:<:]]ca(n't|nt|n t)[[:>:]]/cannot/g" \
  -e "s/[[:<:]](do|does|did|is|was|are|were|could|would|should|have|has|had)(n't|nt|n t)[[:>:]]/\1 not/g" \
  -e "s/n't/ not/g" |
tr -c "a-z0-9'\t\n-" ' ' |
tr -s ' '  >> data/01_three_labels_clean.tsv


