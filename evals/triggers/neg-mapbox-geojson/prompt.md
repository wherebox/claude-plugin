---
name: neg-mapbox-geojson
tags: [trigger]
runs: 3
max_turns: 3
timeout_seconds: 120
allowed_tools: [Skill]
disallowed_tools: [Agent, TaskStop]
---

write a Mapbox GL JS snippet that loads a GeoJSON of Czech regions and colors them on hover
