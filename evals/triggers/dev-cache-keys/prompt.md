---
name: dev-cache-keys
tags: [trigger, dev]
runs: 2
max_turns: 3
timeout_seconds: 120
allowed_tools: [Skill]
disallowed_tools: [Agent, TaskStop]
---

I use @wherebox/sdk in a Node service. How do I generate a signed URL with an expiry for the map and what are the API key types?
