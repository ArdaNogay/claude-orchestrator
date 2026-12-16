# Claude Orchestrator

**English** · [Türkçe](README.tr.md)

> One brain, many agents.

A multi-agent orchestrator for [Claude Code](https://claude.com/claude-code). The model you start your session with becomes the **brain**. It plans the work, routes each subtask to the right agent, model and effort level, runs independent work in parallel, checks every claim against evidence and reports back. You approve the plan; the agents do the work.

It is domain-agnostic (coding, research, writing, analysis) and project-agnostic. It can also put **non-Claude models** to work (opencode's free models, OpenCode Go, codex) through a small adapter skill called `fleet`.

---

## Why another orchestrator?

Most orchestrators send every task to a swarm of agents. This one is built around a few opinions:

1. **Triage first.** Trivial work is done inline, with no plan and no agents. Small work gets a light 5-point plan. Only work that is genuinely large or risky gets the full treatment.
2. **The brain manages, agents build.** The orchestrator keeps its own context clean for planning and judgement.
3. **Approval comes after the plan.** The opening request is never approval for a change task. You see the plan, including which model runs which task and what it costs, then you say yes.
4. **Evidence over claims.** An agent saying "done" proves nothing. Reports must carry test output, diffs, file paths or sources. On bigger tasks an **independent verifier** checks the work.
5. **One writer per file.** Parallel writers run in isolated git worktrees, and contracts pass explicitly between dependent tasks.
6. **Circuit breaker.** After two failed attempts on the same task, the orchestrator stops and escalates to you with a diagnosis instead of looping.
7. **Small core, playbooks on demand.** The core skill is about 130 lines. Domain playbooks load only when the task needs them.

## What's inside

```
skills/
  orchestrator/                 the brain (invoke with /orchestrator)
    SKILL.md                    triage → plan → dispatch → verify → report
    references/
      coding.md                 git preflight, worktrees, contracts, verification checklist
      research.md               sub-questions, sourcing, cross-checking
      writing.md                outline → draft → critique → revise
      brief-template.md         what every agent receives
      report-contract.md        what every agent must return
  fleet/                        adapter for external model CLIs
    SKILL.md
    scripts/run-worker.sh       uniform interface: list / run
agents/
  scout.md        haiku · low      fast read-only reconnaissance
  architect.md    opus · high      design, contracts, trade-offs (read-only)
  builder.md      sonnet · medium  implements within the files it owns
  verifier.md     opus · high      independent checks, never fixes
  researcher.md   sonnet · medium  sourced web research (read-only)
  fleet-worker.md haiku · low      runs an external model, verifies its claims
install.sh
```

## Install

```bash
git clone https://github.com/ArdaNogay/claude-orchestrator.git
cd claude-orchestrator
./install.sh
```

Options:

| Flag | Effect |
|---|---|
| *(none)* | Copy into `~/.claude`, skipping anything that already exists |
| `--link` | Symlink instead of copy, so a `git pull` updates your install |
| `--force` | Replace existing files. The old ones are kept as `*.bak-<timestamp>` |
| `--dry-run` | Show what would happen without changing anything |
| `--uninstall` | Remove what this repo installed |

Then **start a new Claude Code session**, so that the new agents are picked up.

## Usage

```
/orchestrator Add CSV export to the reports page, with tests
```

The brain triages the task, investigates (in parallel where it helps) and presents a plan like this:

| Task | Agent | Model · effort | Cost | Files owned | Depends on |
|---|---|---|---|---|---|
| Map report code and existing exports | scout | haiku · low | paid, low | none | — |
| Implement CSV serializer + endpoint | builder | sonnet · medium | paid | `src/export/*` | 1 |
| Independent verification | verifier | opus · high | paid | none | 2 |

You approve it once, and that approval covers the models too. The brain then runs the plan in waves, verifies the result and reports back. It never commits, pushes, merges or publishes unless you explicitly ask.

### Choosing models yourself

If you say nothing, the brain proposes a model and effort per task, based on difficulty. You can override this for every task or for some of them:

```
/orchestrator Refactor the auth module model=opus effort=high
/orchestrator Write unit tests for utils, use opencode/deepseek-v4.1-flash-free for the builders
```

The brain checks that the model you named actually exists. It never silently swaps it for another.

### Not only code

```
/orchestrator Compare the top 4 vector databases for a 10M-document RAG system
/orchestrator Write a 2-page onboarding guide for new backend developers
```

Research tasks require a source for every claim and cross-check the key ones. Writing tasks go outline → approval → draft → independent critique → revision.

## External models (`fleet`)

`fleet` lets the brain, or you directly, run a task on another model's CLI:

```
List the models fleet can use
Have codex write the migration script, read-only first
Try this refactor with a free opencode model
```

| Provider | Cost tier | Sandbox |
|---|---|---|
| opencode free models (`opencode/*-free`) | free | none: read mode is enforced by the prompt only |
| OpenCode Go (`opencode-go/*`) | subscription | none: read mode is enforced by the prompt only |
| codex | subscription or paid | real (`read-only` / `workspace-write`) |

Planning and final verification always stay on the Claude side. External models are workers, and the verifier has the last word. Any model whose cost is unknown is treated as **paid** and disclosed before use.

## Safety guarantees

- No commits to your branches, pushes, merges, PRs, publishing or deletions without your explicit request
- Your uncommitted changes are never stashed, reset or overwritten
- A test is never reported as passed if it did not run; every check is labelled Passed / Failed / Not executed / Not applicable / Blocked
- Verification done by the implementing agent itself is labelled **non-independent**
- Temporary artifacts are listed in the final report, and nothing is deleted without your approval
- External CLIs never run with no-sandbox flags; opencode gets write access only inside an isolated worktree

## Requirements

- A recent version of Claude Code, with subagents, the skills system and worktree isolation
- `git`, for the coding playbook's isolation features
- Optional: [opencode](https://opencode.ai) and/or [codex](https://github.com/openai/codex) CLIs for `fleet`
- macOS or Linux (bash, perl)

## Project-specific knowledge

The orchestrator deliberately knows nothing about your projects. Put project rules (ports, deploy flow, constraints, hard-won lessons) in each project's `CLAUDE.md`. Claude Code loads that file automatically, so the orchestrator inherits the rules without carrying them.

## Status

This is a young project, so here is exactly what has been verified:

- ✅ Frontmatter of every file parses as valid YAML
- ✅ `fleet` end-to-end smoke test: an opencode free model in read mode returned the expected output and changed no files
- ✅ Adapter timeout handling (exit code 142)
- ⏳ Not exercised yet: the codex adapter (written against `codex exec --help`), opencode write mode, and large parallel worktree runs

Feedback and issues are welcome. If a run goes wrong, the orchestrator's final report and its `.orchestrator/<task>/state.md` file are the most useful things to share.
