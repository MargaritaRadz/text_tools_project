#!/usr/bin/env bash

# 52248,"Burning sensation in right side of the face only Hi everyone.   \n <- break inside a post
# \n                                                                        <- break inside a post (empty line)
# I have been experiencing on and off burning sensation only in my right \n
# side of the face. I think that if it would be anxiety, it’s usually on \n
# both sides. Has anyone experienced something similar?",Anxiety\n          <- record end 
# 52249,,Anxiety\n                                                          <- record end 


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
printf 'index\tstatement\tstatus\n' > data/three_labels_clean.tsv

# remove stray tabs, CRs and ~ | mark record ends with ~ | join all lines | turn markers into line ends
# | remove leading space | parse and filter into TSV | save
tr '\t\r~' '   ' < data/mental_health.csv |
sed -E 's/,('"$labels"')$/&~/' |
tr '\n' ' ' |
tr '~' '\n' |
sed 's/^ //' |
sed -nE 's/^([0-9]+),(.+),(Anxiety|Depression|Normal)$/\1\t\2\t\3/p' |
tr -d '"' >> data/three_labels_clean.tsv


