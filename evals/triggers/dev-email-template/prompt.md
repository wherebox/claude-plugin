---
name: dev-email-template
tags: [trigger, dev]
runs: 2
max_turns: 3
timeout_seconds: 120
allowed_tools: [Skill]
disallowed_tools: [Agent, TaskStop]
---

Add a static 'where is the event' map image to our transactional email HTML template using the Wherebox API. The city comes from a variable.
