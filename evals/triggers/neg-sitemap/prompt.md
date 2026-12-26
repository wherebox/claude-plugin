---
name: neg-sitemap
tags: [trigger]
runs: 3
max_turns: 3
timeout_seconds: 120
allowed_tools: [Skill]
disallowed_tools: [Agent, TaskStop]
---

generate a sitemap.xml for my static site from the files in ./pages
