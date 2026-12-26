---
name: dev-py-409
tags: [trigger, dev]
runs: 2
max_turns: 3
timeout_seconds: 120
allowed_tools: [Skill]
disallowed_tools: [Agent, TaskStop]
---

My Python code calls wherebox.map(area='Nová Ves') and gets a 409 ambiguous error. How should I handle that in the code?
