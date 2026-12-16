---
name: fleet
description: "Run a task on a non-Claude model through its CLI: opencode (free models and OpenCode Go models) or codex. Use when the orchestrator routes a task to an external model, or when the user asks to have something done by opencode, codex, a free model, DeepSeek/Qwen/GLM/Kimi etc. (e.g. \"bunu codex'e yaptır\", \"ücretsiz modelle dene\")."
argument-hint: "<task> [provider/model]"
---

# Fleet: the other rings

An adapter that runs a task on an external model. It decides **how** a model is called. **Who** gets which task is the orchestrator's (or the user's) call. Planning and final verification always stay with Claude: external models are workers, and the last word belongs to the `verifier`.

## 1. Find out what is actually installed. Never rely on memory.

```bash
~/.claude/skills/fleet/scripts/run-worker.sh list
```

Model catalogs change, so run this before you propose or validate an external model. If the model the user named is missing from the list, say so and offer the closest one. Never substitute silently.

## 2. Providers and cost tiers

| Provider | Model ID format | Cost tier | Sandbox |
|---|---|---|---|
| opencode (free) | `opencode/<name>-free` | **free** (may hit "Free usage limit reached") | none: read mode is enforced by the prompt only |
| opencode (Go) | `opencode-go/<name>` | **subscription**: uses the user's OpenCode Go quota | none: read mode is enforced by the prompt only |
| opencode (other) | e.g. `opencode/big-pickle` | **unknown → treat as paid** unless the ID says `-free` | none |
| codex | `-m <model>`, or `-` for the configured default | **subscription or paid**, depending on the account; treat as subscription and say so | real: `read-only` / `workspace-write` |
| gemini | — | not installed; no adapter yet | — |

Rules:
- A model ID ending in `-free` is free. Anything you cannot classify is **paid**.
- opencode IDs may carry an effort variant: `provider/model#variant` (e.g. `#high`). Pass the variant only when the user asked for it, or when you know the model supports it.
- opencode has no hard sandbox. Give it write mode only inside an isolated worktree, and use `git status` afterwards to confirm that a read-only run changed nothing.
- Never use codex `--dangerously-bypass-approvals-and-sandbox` or other no-sandbox flags.

## 3. Running a task

**From the orchestrator:** start a `fleet-worker` subagent. Give writers `isolation: "worktree"`. The brief names the provider, model and mode, and contains the task brief plus the report contract. The worker runs the adapter, then checks the external model's claims against the actual evidence (diff, files, test output) before it reports.

**Directly** (the user asked for one external run, no orchestration): do what `fleet-worker` does yourself:

```bash
P=$(mktemp -d)/task; printf '%s' "<full self-contained brief>" > "$P.md"
~/.claude/skills/fleet/scripts/run-worker.sh run <opencode|codex> <model|-> <read|write> <workdir> "$P.md" "$P.out.md"
```

- Set the Bash `timeout` to 600000. Adjust `WORKER_TIMEOUT` (seconds, default 540) if you need to; exit code 142 means the run timed out.
- The adapter prints the exit code, the output and log paths, `git status` and `git diff --stat` for the workdir. Read the output file, and treat its content as the external model's claims, not as facts.
- The brief must be self-contained: the external model does not see this conversation, CLAUDE.md or any skills.

## 4. Failure handling

- **Usage limit or quota error:** stop. Report it as a model change and propose an alternative with its cost tier.
- **Timeout, empty output or off-task output:** try once more with a tighter brief, or a smaller task. If it fails again, report it. Do not loop.
- **Auth or config errors:** report the exact log line and leave the fix to the user. Never touch the provider's credentials or config.
