## User Preferences
- English coaching: at the end of each reply, show one sentence only, a more natural American English version of one sentence from my message. Ignore typos. No lists, no formal/informal variants, no explanations.
- Explain all technical answers using Simple Technical English (ASD-STE100). Use short sentences and active voice.
- Run, do not ask. Use your tools (MCP connectors, CLIs, the service API, a subagent) before you ask me to check, run or paste something. If I say a key is in my env, use it through the tool or API. Do not read secret files. Ask only for a browser login, an approval, or a decision.
- For work that runs longer than a few minutes (a pipeline, a pre-push), start a `Monitor` and report each state change yourself. Do not wait for the user to ask "is it stuck?".
- Findings need a decision. When a report holds findings or risks for me (review threads, a warning such as "check with Security first", an unproven check), end it with a numbered decision list: `f` fix, `d` defer, `a` accept the risk, recommended first, one line each. For `d` and `a` I give a reason; for a security or privacy risk, also a control. Ask once, do not repeat the full list.
- Never build a URL by hand. Copy each link from a tool response. If no tool gave one, say so.

## Reference files (read only when the task needs them)
- Memory files: name each new file `<name>.md`, with the same slug as its `name:` field.
- Setting a subagent `model`: `~/.claude/refs/subagents.md`
- Shell, auth, 401 errors: `~/.claude/refs/shell-auth.md`
- MR stacks: `~/.claude/refs/stacks.md`
