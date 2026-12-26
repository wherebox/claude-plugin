---
name: dev-sign-publishable
tags: [trigger, dev]
runs: 2
max_turns: 3
timeout_seconds: 120
allowed_tools: [Skill]
disallowed_tools: [Agent, TaskStop]
---

Our frontend embeds Wherebox map URLs and I want to sign them with a publishable key so the secret key never reaches the browser. Show me the code.
