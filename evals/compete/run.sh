#!/bin/bash
# Competition probe: which skill fires for each prompt in YOUR real environment (your user skills, other
# plugins and claude.ai skills loaded), with this plugin added via --plugin-dir. `claude plugin eval` runs in a
# sandbox without user skills, so it cannot see competition from web-map skills such as create-map.
# Only the Skill tool is allowed: nothing renders, nothing reaches the API.
#   evals/compete/run.sh <out-dir> [repetitions=2]
# prompts.tsv: <expected>\t<prompt>; expected = loc (locator-map), web (an interactive web-map skill), amb (either).
HERE=$(cd "$(dirname "$0")" && pwd); PLUGIN=$(cd "$HERE/../.." && pwd)
OUT=$(mkdir -p "$1" && cd "$1" && pwd); REPS=${2:-2}; : > "$OUT/results.tsv"
i=0
while IFS=$'\t' read -r exp prompt; do
  for _ in $(seq 1 "$REPS"); do
    i=$((i+1)); f="$OUT/$i.jsonl"
    ( cd "$OUT" && claude -p "$prompt" --plugin-dir "$PLUGIN" --allowedTools Skill \
        --disallowedTools Bash Write Edit WebFetch Agent --max-turns 2 --output-format stream-json --verbose > "$f" 2>/dev/null
      sk=$(grep -o '"name":"Skill","input":{"skill":"[^"]*"' "$f" | head -1 | sed 's/.*"skill":"//;s/"$//')
      printf '%s\t%s\t%s\n' "$exp" "${sk:-none}" "$prompt" >> "$OUT/results.tsv" ) &
    while [ "$(jobs -r | wc -l)" -ge 4 ]; do sleep 1; done
  done
done < "$HERE/prompts.tsv"
wait
sort "$OUT/results.tsv" | uniq -c
