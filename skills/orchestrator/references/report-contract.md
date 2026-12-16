# Report contract

Paste this under every brief. Every agent ends with exactly this structure, kept under ~40 lines unless the task is a research or analysis deliverable.

```
STATUS: done | partial | blocked | failed

SUMMARY: <2–4 sentences: what you did and what you found>

CHANGES: <files created/modified/deleted with one line each, or "none">

EVIDENCE:
- <command run → key output line(s), test counts, file:line refs, source URLs>
- Each check: Passed | Failed | Not executed | Not applicable | Blocked

CONTRACT PROVIDED: <the exact interface/outline/findings downstream needs, or "none">

ARTIFACTS: <temp files, logs, screenshots, worktree path/branch, or "none">

OPEN ISSUES: <blockers, risks, assumptions, questions for the orchestrator, or "none">
```

Rules:
- Never write "Passed" for a check that did not run.
- Quote real output. Never paraphrase a result into something stronger.
- Keep long material (full logs, long findings) in a file and reference its path.
