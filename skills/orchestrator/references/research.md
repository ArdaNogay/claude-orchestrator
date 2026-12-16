# Playbook: research

For fact-finding, comparisons, market and technical research, literature reviews.

## Roster

| Role | Agent | Typical model |
|---|---|---|
| Quick lookups, source discovery | `scout` / `researcher` | haiku · low |
| Deep dive on one sub-question | `researcher` | sonnet · medium |
| Cross-check key claims | `verifier` | opus · high |

## Method

1. **Split the question** into 2–6 sub-questions that don't overlap, then put them in the plan. A cheap research task is read-only and needs no approval. A mass or paid fan-out still does (core §3.3).
2. **Give each researcher a distinct angle**, such as official docs, independent benchmarks, recent news or critics, so the agents don't all return the same top results.
3. **Every claim needs a source:** URL, title and date. Mark anything unsourced as inference.
4. **Verify the key claims** (numbers, dates, anything the conclusion rests on) with a `verifier`, using at least 2 independent sources. Report source conflicts; never hide them.
5. **Freshness:** record the as-of date. Prices, availability and versions go stale fast.
6. **You synthesize** the final answer from the reports. Never just concatenate them.

## Done-criteria

- Every sub-question is answered or explicitly marked open.
- Each key claim has a source and passed the cross-check.
- Confidence (high / medium / low) is stated for each conclusion.

## Report shape

Answer first. Then the findings by sub-question, with sources. Then conflicts and open questions. Then the method: who searched what, and as of which date.
