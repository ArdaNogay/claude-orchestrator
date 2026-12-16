# Brief template

The agent starts with zero context. Fill in every field that applies and delete the rest. Aim for 15–40 lines: long enough to work alone, short enough to stay focused.

```
ROLE: <scout | architect | builder | verifier | researcher | fleet-worker> for task <id> of "<overall goal>"

OBJECTIVE: <one sentence: what exists or is known when you are done>

CONTEXT:
- <only what this agent needs: background, decisions already made, relevant paths or URLs>

CONTRACTS YOU CONSUME: <verbatim upstream contract, or "none">
CONTRACT YOU PROVIDE:  <the exact shape downstream tasks rely on, or "none">

SCOPE:
- Files you own (may modify): <list, or "none: read-only">
- Do not touch: <list or rule>
- Working dir / branch: <path / branch, or "isolated worktree">

CONSTRAINTS: <style, compatibility, frozen layers, budget, time>

DONE WHEN:
- <checkable criterion 1>
- <checkable criterion 2>

RULES:
- Report only to the orchestrator. Never address the user.
- Do not commit to user branches, push, merge, publish, send or delete user data.
  (Local commits on your own isolation-worktree branch are fine.)
- If something blocks you or you would need to go out of scope: stop and report it. Do not improvise.
- Never weaken a test or a requirement in order to pass.

OUTPUT: follow the report contract exactly (references/report-contract.md, pasted below).
```

Always paste the report contract under the brief. The agent cannot read this skill.
