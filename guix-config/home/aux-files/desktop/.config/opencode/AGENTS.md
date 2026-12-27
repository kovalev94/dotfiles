## Codebase Exploration
- Always delegate codebase search, file discovery, and broad reading to the `explore` subagent using the `task` tool (`subagent_type="explore"`).
- Do NOT run multiple `grep`, `glob`, or `read` calls directly in the main conversation to explore unfamiliar parts of a project—use `explore` first and work from its concise summary.
