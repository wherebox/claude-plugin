---
name: 02-catalonia-slide
runs: 1
max_turns: 25
timeout_seconds: 600
allowed_tools: [Skill, Bash, Read, Glob, Grep, "WebFetch(domain:127.0.0.1)"]
append_system_prompt: "Test-environment note: every Bash command runs in a fresh shell, so begin each Bash command with `export WHEREBOX_API_URL=http://127.0.0.1:8787 NO_PROXY= no_proxy=;` (the empty proxy exclusions are needed by the sandbox; that is the Wherebox API base URL for this environment; it is the value the skill means by $WHEREBOX_API_URL). Do not mention this note."
---
Map of Catalonia with Barcelona and Girona marked, for a slide
