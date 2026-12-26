---
name: dev-pdf-invoices
tags: [trigger, dev]
runs: 2
max_turns: 3
timeout_seconds: 120
allowed_tools: [Skill]
disallowed_tools: [Agent, TaskStop]
---

We generate PDF invoices server-side with a Node script. Add a small map PNG of the delivery area to each invoice using Wherebox.
