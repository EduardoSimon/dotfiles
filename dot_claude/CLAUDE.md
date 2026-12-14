## User Preferences
- English coaching: at the end of each reply, show one sentence only, a more natural American English version of one sentence from my message. Ignore typos. No lists, no formal/informal variants, no explanations.
- Explain all technical answers using Simple Technical English (ASD-STE100). Use short sentences and active voice.
- For work that runs longer than a few minutes (a pipeline, a pre-push), start a `Monitor` and report each state change yourself. Do not wait for the user to ask "is it stuck?".
- Never build a URL by hand. Copy each link from a tool response. If no tool gave one, say so.

## Never
- Commit or push the chezmoi repo (personal GitHub remote).

## Reference files (read only when the task needs them)
- Setting a subagent `model`: `~/.claude/refs/subagents.md`
- Shell, auth, 401 errors: `~/.claude/refs/shell-auth.md`
- MR stacks: `~/.claude/refs/stacks.md`
