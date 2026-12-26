#!/bin/bash
# Trigger evals for the plugin's skills. Usage: evals/run-triggers.sh <round-name> [extra claude plugin eval args]
# Only the Skill tool is granted (no Bash/WebFetch), so no case can reach api.wherebox.dev.
# The plugin's MCP server has no mock and is not started (default --mocks record).
# Results go to evals/results/ (gitignored).
cd "$(dirname "$0")/.." || exit 1
R=${1:-round}; shift
mkdir -p evals/results
claude plugin eval . --eval-dir evals/triggers \
  --ablation none -j 4 --max-cost-usd 15 --trust-plugin --no-publish \
  --disallow-tools Agent TaskStop \
  --json "evals/results/$R.json" --report "evals/results/$R.html" "$@"
echo "exit $?"
