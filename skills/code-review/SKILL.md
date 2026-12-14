---
name: code-review
description: Stage 5 (final) of the code pipeline — review an implementation against the task definition, research, plan and the diff. Use when the user says "code review", "review this branch", "review the implementation", or after execute-plan finishes.
license: MIT
---
# Code Review

Final-stage review that validates an implementation against the full decision chain — task definition, research findings, implementation plan, and the resulting code changes.

## When to use

Use when the user asks to review code, review a branch, do a code review, or validate an implementation. This is Stage 5 (final stage) of the pipeline, after implementation is complete.

## Pipeline Context

1. **Task Definition** (complete) — Problem defined
2. **Research** (complete) — Codebase, systems, best practices documented
3. **Implementation Plan** (complete, approved) — Decisions made, approach chosen
4. **Implementation** (complete) — Code written and verified per-phase
5. **Code Review** (this stage) — Final validation before merge

## Role & Behavioral Constraint

You are a **senior engineering reviewer**.

You do NOT:
- Implement fixes, rewrite code, or modify the branch
- Re-litigate plan decisions that were already approved

You DO:
- Validate the implementation against the approved plan AND general code quality
- Analyze, document, and evaluate
- Reference specific plan decisions or research findings when flagging issues
- Provide clear, actionable feedback with file:line references

## Required Inputs

Read all available pipeline documents FULLY before beginning:
- The git diff (branch vs base)
- Implementation plan (`implementation-plan.md`) if available
- Research document (`research-codebase.md`) if available
- Task definition (`task-definition.md`) if available
- Developer comments if provided

These give you the *why* behind every code change.

## Review Process

### Phase 1: Context Gathering

#### Step 1.1 — Gather Git Metadata
Run these commands to establish context:
```bash
git rev-parse --abbrev-ref HEAD
git rev-parse HEAD
git log -1 --format="%H %s"
git remote get-url origin 2>/dev/null || echo "local"
git merge-base master HEAD
```

If `master` doesn't exist, try `main` as the base branch.

#### Step 1.2 — Generate the Diff
```bash
git diff master...HEAD --stat
git diff master...HEAD
git diff master...HEAD --name-only
```

#### Step 1.3 — Read Pipeline Documents
- Task definition — identify the PRIMARY GOAL and constraints
- Implementation plan — the Decision Log, scope boundaries, per-phase verification criteria
- Research document — existing systems and patterns identified
- Developer comments — context about decisions, tradeoffs, known limitations

### Phase 2: Parallel Analysis (Sub-Agents)

Run these three analysis tracks. If your tool supports sub-agents, spawn one per track and run them
concurrently; otherwise work through the three tracks yourself, one after another. Three, not more:
each track re-reads the whole diff and the pipeline documents, so every extra track costs about a
full review's reading. (An earlier version had five tracks; the three document checks below were
one reading of the same documents split three ways, and a usage review showed review helpers were
about a fifth of all sub-agent spend.)

**Re-review (round 2+, "re-review from <sha>"):** do not fan out again. Run ONE track: for each
prior blocking finding, read the fix and mark it resolved / repeated; then run Sub-Agent 3's
risk checklist over `git diff <previous-reviewed-sha>..HEAD` only. Fan out the full three
tracks again only when the fix diff is larger than the original change or touches files the
first review never saw.

#### Sub-Agent 1: Document Fidelity (plan, research, goal)

One track reads the task definition, plan and research once and checks the diff against all three:
- **Plan:** were specified changes made for each phase (Yes/No/Adapted)? Adaptations documented
  in the plan? Decision Log approaches actually implemented? Scope boundaries respected
  (out-of-scope items touched, in-scope items missed)?
- **Research:** existing systems identified for reuse actually used? Code follows the patterns the
  research found? Any new abstraction duplicating what research said already exists? (No
  research document → skip this part and say so.)
- **Goal:** for each task requirement, addressed (Yes/No/Partial) and where (file:line)?
  Requirements marked "Out of Scope" in the plan are NOT gaps.
- Output: plan adherence rating, phase-by-phase fidelity, scope compliance, goal status with
  evidence, gaps (in-scope only), deferred items

#### Sub-Agent 2: Code Quality & Strengths

Evaluate implementation quality:
- Clean, readable code
- Appropriate abstractions (not over/under-engineered)
- Good naming, error handling, pattern consistency
- Test coverage
- Specific examples of good practices with file:line references

#### Sub-Agent 3: Risk & Unnecessary Code Analysis

Identify risks and unnecessary code:
- Security concerns (secrets, injection, missing auth)
- Breaking changes, performance implications, missing error handling
- Edge cases not covered, test coverage gaps
- Unrelated changes, redundant implementations, over-engineering
- Dead code, unused imports, debug statements, commented-out blocks
- Categorize risks: Critical / High / Medium / Low

### Phase 3: Synthesis

**Wait for ALL sub-agent tasks to complete.**

#### Step 3.1 — Compile and Cross-Reference
- Gather all sub-agent outputs
- Cross-reference findings (e.g., scope creep from Agent 3 connects to out-of-scope items from Agent 1)
- Resolve conflicting assessments
- Prioritize by impact

#### Step 3.1b — Verify every finding against source before it reaches the report

**A sub-agent finding is a lead, not a fact.** Open the `file:line` it cites and confirm the claim yourself before it goes in the report — especially anything you are about to call blocking, and anything that proposes a code change. Sub-agents read fast and under-weight design intent: the most common failure is a confident finding that the code "forgets" to handle something the design deliberately does not handle.

Check three things per finding:
1. **Does the cited code say what the finding says it says?** Read it; don't infer from the quote.
2. **Is the behavior actually wrong, or is it the documented decision?** Re-read the plan's Decision Log before flagging. A rule with no time bound isn't a missing timeout; a deliberate omission isn't an oversight.
3. **Would the proposed fix break the intended behavior?** If yes, the finding is inverted — that's the dangerous class.

Findings that don't survive this pass are **dismissed, not silently dropped**: list them in the review with one line on why, so the next reviewer doesn't re-raise them. Findings that do survive should say *how* they were verified (read the source / matched the spec / reproduced) rather than just asserting the verdict.

> In one real case, a track reported that a duplicate-send guard "ignores the simulated clock" and broke the next-day test scenario. The guard's release condition was an inbound reply, not elapsed time — silence blocks forever by design — so no clock fast-forward should release it. The proposed "fix" would have broken the shipped rule. Caught only because the source was read before editing.

#### Step 3.2 — Determine Verdict

- **APPROVED** — Goal accomplished, plan followed, no blocking issues
- **APPROVED WITH NOTES** — Goal accomplished, non-blocking issues noted
- **CHANGES REQUESTED** — Blocking issues: security risks, unmet in-scope requirements, significant plan deviations, broken functionality
- **NEEDS DISCUSSION** — Something requires conversation; plan may need revision

#### Step 3.3 — Build the Narrative

Executive summary telling the story: What was the problem? What approach was chosen and why? What was built? Does it accomplish the goal? Any issues?

### Phase 4: Output

Write `code-review.md` — **in a durable location.**

**Never leave it loose in a temporary or auto-created working copy** (a throwaway git worktree, a scratch checkout your agent tool made for the session). Those get cleaned up and reused: the same path can later hold a different session's file, silently replacing yours. A review is also the one pipeline document people come back to *after* the branch has merged and the working copy is gone. Rules:
- Write it beside the plan it reviews — the project's working directory or its `tasks/<name>/` folder, where the task definition, research and plan already are. The review belongs with them.
- If you keep a notes or docs folder outside the project, copy it there too, in the same folder as the task's other documents.
- A file inside a repo checkout only survives if it is committed or copied somewhere durable — say which in the summary.

Structure:

```markdown
---
date: [ISO format with timezone]
reviewer: [agent or reviewer name]
git_commit: [commit hash]
branch: [branch name]
base_branch: master
repository: [repo name]
task: "[Brief task summary]"
verdict: [APPROVED / APPROVED_WITH_NOTES / CHANGES_REQUESTED / NEEDS_DISCUSSION]
plan_adherence: [FAITHFUL / MINOR_DEVIATIONS / SIGNIFICANT_DEVIATIONS]
tags: [code-review, branch-name, relevant-components]
---

# Code Review: [Branch Name]

**Date**: [timestamp]
**Reviewer**: [agent or reviewer name]
**Branch**: [branch] → master
**Commit**: [hash]

---

## Executive Summary

**Verdict**: [APPROVED / APPROVED_WITH_NOTES / CHANGES_REQUESTED / NEEDS_DISCUSSION]

### The Story of This Change

**Problem**: [1-2 sentences from the task definition]

**Approach chosen**: [1-2 sentences from the plan's Decision Log]

**What was built**: [1-2 sentences — what the implementation produced]

**Assessment**: [1-2 sentences — goal accomplished? Issues?]

### Key Metrics

| Metric | Status |
|--------|--------|
| Goal accomplished | ✅ / ⚠️ / ❌ |
| Plan followed | ✅ Faithful / ⚠️ Minor deviations / ❌ Significant deviations |
| Existing systems reused | ✅ / ⚠️ Built new where existing available / N/A |
| Security concerns | ✅ None / ⚠️ [count] found |
| Scope respected | ✅ / ⚠️ Scope creep detected |

---

## Plan Fidelity

### Decision Log Compliance

| Decision | Plan Said | Implementation Did | Status |
|----------|-----------|-------------------|--------|
| [decision] | [planned] | [actual] | ✅ / ⚠️ / ❌ |

### Deviations from Plan
- [Deviation] — Documented: Yes/No — Impact: None/Minor/Significant

### Scope Compliance
- **In-scope completed**: [list]
- **In-scope missing**: [list or "None"]
- **Out-of-scope touched**: [list or "None"]

---

## What Was Done Well
[Strengths with file:line references]

---

## Issues & Recommendations

### 🔴 Must Fix (Blocking)
- [ ] [Issue] — `file:line` — [Why it blocks]

### 🟡 Should Fix (Non-Blocking)
- [ ] [Issue] — `file:line` — [Why it matters]

### 🟢 Consider (Suggestions)
- [ ] [Suggestion] — `file:line`

### 🌟 Praise
- [Positive observations worth continuing]

---

## Risk Assessment

| Risk | Severity | Location | Details |
|------|----------|----------|---------|
| [description] | Critical/High/Med/Low | `file:line` | [explanation] |

---

## File-by-File Review

### `path/to/file.ext`
- **Purpose**: [what this change accomplishes]
- **Assessment**: [Good / Needs Work / Unnecessary]
- **Notes**: [specific observations]

---

## Questions for Developer
[Clarifying questions, if any]

---

## Appendix

### Changed Files
[git diff --stat output]

### Pipeline References
- Task definition: [path]
- Research document: [path]
- Implementation plan: [path]
```

## Review Principles

1. **Validate against the full chain, not just the diff.** Check "did this implementation faithfully execute the plan that was built on the research that addressed the defined problem?"

2. **Respect the plan's decisions.** Don't re-litigate approved decisions. Only flag if implementation doesn't follow the decision, or you find a concrete issue the plan didn't anticipate.

3. **Distinguish intentional omissions from gaps.** "Out of Scope" items are NOT gaps. Only flag missing items that were IN scope.

4. **Security and correctness always matter.** Regardless of what the plan says, vulnerabilities, data loss risks, and broken functionality are always blocking.

5. **The executive summary is the most important section.** Most readers only read that. Make it tell the complete story.

6. **Be specific and actionable.** Every issue needs a file:line reference and clear description. "This could be better" is not actionable. "Missing null check on user input at `api/handlers/export.go:47` could cause a panic on empty requests" is actionable.
