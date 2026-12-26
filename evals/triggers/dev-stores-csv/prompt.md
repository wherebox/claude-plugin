---
name: dev-stores-csv
tags: [trigger, dev]
runs: 2
max_turns: 3
timeout_seconds: 120
allowed_tools: [Skill]
disallowed_tools: [Agent, TaskStop]
---

write a script that generates a map PNG for each of our 200 store locations from stores.csv using the Wherebox API
