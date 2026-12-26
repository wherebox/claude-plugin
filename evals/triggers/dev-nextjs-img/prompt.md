---
name: dev-nextjs-img
tags: [trigger, dev]
runs: 2
max_turns: 3
timeout_seconds: 120
allowed_tools: [Skill]
disallowed_tools: [Agent, TaskStop]
---

In our Next.js app router page for the contact page, add a locator map <img> showing our office city using the Wherebox SDK. Look at the app/contact/page.tsx pattern and wire it in.
