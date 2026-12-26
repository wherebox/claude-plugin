---
name: neg-arch-map
tags: [trigger]
runs: 3
max_turns: 3
timeout_seconds: 120
allowed_tools: [Skill]
disallowed_tools: [Agent, TaskStop]
---

draw a map of the code architecture of this repository, which modules call which
