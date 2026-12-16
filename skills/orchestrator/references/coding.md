# Playbook: coding

For code, config, tests, migrations and infrastructure.

## Roster

| Role | Agent | Typical model |
|---|---|---|
| Map the codebase, find call sites, inventory | `scout` | haiku · low |
| Design, contracts, risky decisions | `architect` | opus · high |
| Implement within owned files | `builder` (or `fleet-worker` for cheap or free work) | sonnet · medium |
| Independent check: tests, review, regressions | `verifier` | opus · high |

## Git preflight (change tasks; delegate it to the first agent)

The first agent reports:
- the current branch
- `git status`: uncommitted user changes and untracked files
- whether `orchestrator/<slug>` already exists

Rules:
- Never stash, reset, discard or overwrite user changes. Never assume the working tree is clean.
- The task branch is `orchestrator/<slug>`. If that name is taken, propose `orchestrator/<slug>-2` or ask. Never reuse a branch silently.
- If the main checkout holds another session's branch or work, do not switch it. Run the task in a separate worktree.
- **Not a git repo:** ask before proceeding without a branch. Parallel writers are then allowed only on disjoint files.

## Isolation

- **Single writer (Light):** the builder works on the task branch in the main checkout.
- **Parallel writers:** each builder runs with `isolation: "worktree"` on its own worktree branch. Local commits on those throwaway worktree branches are part of the approved plan.
- **Integration:** a final `builder` merges the worktree branches into `orchestrator/<slug>` and resolves conflicts, guided by the recorded contracts.
- Never merge into the main branch and never push without the user's explicit request.

## Contracts first

When the backend, frontend, DB or other layers depend on each other, the `architect` or the upstream builder must first publish the shared contract: endpoints, types, schemas, signatures. Downstream builders code against the recorded contract, never against assumptions.

## Verification checklist

Mark each item Passed, Failed, Not executed, Not applicable or Blocked:
- requirements coverage
- build
- type check
- lint
- unit tests
- integration and E2E tests
- regressions
- security (when touched)
- migration safety (when touched)

Lessons that hold in every project:
- **Never weaken a test or assertion to make it pass.** A failing constraint is a design input. Apply the plan's fallback, or escalate.
- **Name the verification method.** Example: "Playwright headless click", not "browser verified". Never imply a stronger check than the one that ran.
- **Frozen layers.** For "appearance only" or "refactor only" tasks, the plan names the layers that must not change (logic, texts, data, routes). The verifier diff-checks exactly those layers.
- **New external dependency → inventory before adoption.** Record the endpoints, keys, quotas, cost, CORS, the failure behaviour and the exit options.
- **No CI visibility?** Say that CI was not observed. Verify by other means instead (build locally, check the live deploy).
- **Re-inventory after the last round.** Re-run the temporary-artifact inventory after the final verification round, because reruns regenerate build outputs.
- **Dev servers.** Stop only the processes the task started, by PID. Never stop editor, agent or system listeners.
