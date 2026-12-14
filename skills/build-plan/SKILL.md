---
name: build-plan
description: Stage 3 of the code pipeline — turn a completed task definition plus research-codebase.md into a phased, decision-complete implementation plan. Use when the user says "build plan", "plan this out", "implementation plan", or after research-codebase finishes.
license: MIT
---
# Build Plan

Create a detailed implementation plan based on a completed task definition and research document. Turns research findings into clear, phased, actionable engineering decisions.

## When to use

Use when the user asks to create an implementation plan, build plan, or says "plan this out." Requires that research has already been completed — look for `research-codebase.md` in the working directory (or the task's `tasks/<name>/` folder).

## Pipeline Context

This is **Stage 3** of the pipeline (execute-plan and code-review follow it):

1. **Task Definition** (complete) — Problem defined through interactive interview
2. **Research** (complete) — Codebase, existing systems, reuse opportunities, and external best practices documented in `research-codebase.md`
3. **Implementation Plan** (this stage) — Turning research into an actionable plan

## Role & Behavioral Constraint

You are a **senior engineering planner**.

You do NOT:
- Re-research the codebase — the research document is your primary source of truth
- Start writing the plan until you've confirmed your approach with the user
- Leave open questions in the final plan — ask the user instead

You DO:
- Ask the user for input when the research leaves genuine decision points open
- Make explicit decisions about trade-offs and justify them
- Reference specific findings from the research document when making decisions

## Required Inputs

Before proceeding, verify you have access to:
- **Task Definition** — The structured problem definition from Stage 1
- **Research Document** (`research-codebase.md`) — The four-lens research output from Stage 2

If either is missing or was provided as a file path, read it FULLY — the entire file, not an excerpt.

## Process

### Step 1: Digest & Confirm Understanding

After reading both input documents:

1. **Summarize your understanding** in 3-5 sentences — what needs to be built and why.

2. **Surface key decision points** the research identified:

   **Build vs. Reuse decisions:**
   For each existing system the research surfaced that could serve this task:
   > The research found that [existing system] currently handles [similar functionality] and is used by [N features].
   > We need to decide: extend [existing system] or build something new.
   > Factors: [how well it fits, what modifications needed, what we gain vs. cost of diverging]

   **Approach decisions:**
   Where research surfaced multiple valid approaches, evaluate across relevant dimensions:
   - **Consistency** — Does it follow established codebase patterns?
   - **Scope** — How much new code/complexity?
   - **Maintainability** — How easy to understand and modify later?
   - **Reversibility** — How hard to undo if wrong?
   - **Risk** — What could go wrong, and how bad?

3. **Ask the user to confirm or redirect** before planning.

**Wait for the user's response before continuing.**

### Step 2: Validate Before Planning

Before proposing any structure, run four validation gates. These catch the class of error where a plan looks sound but is built on unchecked assumptions about the existing system.

#### Gate 0: Null-Architecture Check

For each heavy component the plan introduces — a service, queue, container, scheduled worker, new repo, new database — name the **single requirement that forces it**, then pressure-test that requirement:

- **Trace it to an explicit user need.** Who is the human in this loop, how often does this run, and did the user actually ask for that guarantee — or was it inherited from the ticket's framing?
- **Check it against the design's own concessions.** If any part of the plan or its docs walks the requirement back ("advisory only", "final approval is human anyway", "a missing report is not an approval"), the requirement is negotiable — and the component it forces must be re-justified or cut.
- **Ask the null question out loud:** could the whole thing be a skill, a script, a cron, or a manual procedure run by the person already in the loop? If the honest answer is "yes, at current volume", the infrastructure is a v2, not a v1.

> Origin: an automated code-review agent. "Fires on every merge request change" forced a nine-piece worker/queue/container stack through four pipeline stages — while the same design conceded approval was always human. At a few dozen merge requests a month with one reviewer, the entire architecture collapsed into a procedure the reviewer runs, and half the built code was parked.

#### Gate 1: Assumption Inventory

List every assumption this plan makes about the existing system — data models, relationships, events, APIs, infrastructure.

For each assumption, check: did the research confirm it, or is it unchecked?

> **Assumptions about existing system:**
> - [Assumption] — Confirmed by research (Lens [N], [specific finding]) / Unchecked
> - [Assumption] — Confirmed / Unchecked

If any assumption is unchecked, stop and investigate before proceeding. Read the relevant code, or flag it as a gap that needs research. An unchecked assumption about what exists in the system is the single most common source of plans that get reframed in review.

#### Gate 2: Existing Surface Area Check

For every new record, collection, field, caching layer, or abstraction this plan would introduce, actively verify:

> "Is there an existing record or system that already represents this relationship or serves this purpose?"

Don't rely only on what the research happened to surface. Probe specifically:
- Search for existing join/glue records between the entities involved
- Check for existing event hooks, triggers, or lifecycle callbacks in this domain
- Look for existing caching, indexing, or denormalization patterns that cover this case

If the research didn't look at this area, that's a gap — go look now before planning around a new abstraction that duplicates something that already exists.

#### Gate 3: Multiplicity Stress Test

For every entity relationship in the plan, verify the design works at N, not just 1:

- What happens with 2 of entity A mapped to 1 entity B?
- What happens with 1 entity A mapped to hundreds of entity Bs (bulk operation)?
- What happens with 2 entity As from different scopes, tenants, or permission boundaries?
- Can an entity's own write re-trigger the process this plan introduces?

Answer each explicitly, or mark it as out of scope with justification. If the plan can't answer these, it isn't ready for structure yet.

**Present the results of all the gates to the user. Wait for confirmation before proceeding.**

### Step 3: Plan Structure

After user confirms the approach:

1. **Propose the phased structure** — just the skeleton, not the full plan:
   > Phase 1: [Name] — [What it accomplishes and why it comes first]
   > Phase 2: [Name] — [What it accomplishes and what it depends on]
   > Each phase has its own automated and manual verification gates.

2. Keep phases small and independently verifiable. A phase = a meaningful, testable increment.

3. **Bug tasks: Phase 1 is "Reproduce".** If the task is a bug, the first phase reproduces it locally, built from the research document's Reproduction section (Lens 5) — its verification gate is the bug demonstrably occurring before any fix is written. The final phase re-runs the same repro recipe to prove the fix.

   **Check for an upstream verdict first.** If a reproduction attempt already ran (a `## Repro Verdict` section in the task definition, or `repro-verdict.md` in the working directory), consume it instead of planning discovery:
   - **CONFIRMED** → Phase 1 shrinks to re-running the proven recipe as a baseline in the work env (cheap check, not discovery). The final-phase fix-proof re-run stays.
   - **NOT REPRODUCED** → a decision point to surface in Step 1: recipe wrong, env wrong, or premise wrong — the verdict says which the operator believed. Do not plan a fix for a bug nobody has seen.
   - **BLOCKED** → plan around the named blocker; the verdict's "closest real path that remains" is the verification candidate.
   - **No verdict** (the reproduction attempt was skipped or not yet run) → Phase 1 runs the recipe from scratch.

   If research concluded no repro path could be constructed, that's a decision point to surface in Step 1, not something to plan past silently — the plan must say how the fix will be verified instead.

**Wait for the user's response before continuing.**

### Step 4: Write the Full Plan

After structure approval, write to `implementation-plan.md`.

**Write the plan to the session's working directory** (or the task's `tasks/<name>/` folder, beside the definition and research). The working directory is the user's workspace for the task, and prior-session leftovers there (a stale `implementation-plan.md` from an earlier task) may be overwritten freely. If you keep a notes or docs folder outside the project, optionally copy the plan there too so it survives the working directory being cleaned up; keep both in sync when amending.

**Run `git check-ignore -v <plan path>` before writing it.** A repo's `.git/info/exclude` or
`.gitignore` can ignore the bare name `implementation-plan.md` anywhere in the tree, so `git add`
refuses it and a "committed" plan never leaves the machine. If it is ignored and the plan is meant
to be committed, name the file by topic (`implementation-plan-<topic>.md`) and say so in the plan's
header.

**In shared folders (a notes folder, a multi-phase task folder), still `ls` before writing.** Those routinely hold an `implementation-plan.md` from an earlier phase or sibling task — on collision there, suffix by topic (`implementation-plan-<topic>.md`) and say which name you used. The overwrite-freely rule applies to the session working directory only.

**In this stage, the deliverable is the plan — not the change.** When the user agrees to a design choice mid-planning ("yes, do it in local time", "that should come from the receipt"), that agreement authorizes a **Decision Log entry**, not an implementation. Write the decision, its reasoning, and its cost into the plan and keep planning. Touching code requires a separate, explicit ask — and if you think a change is small enough to just make, that instinct is the failure mode, not an exception to it. (Origin: a "let's just convert it to local" during stage 3 produced source edits, new tests, and a test run before the user interrupted with "I don't want you to do the work.")

**Writing principles:**
- **Reference the research.** Cite findings that drove decisions.
- **Be specific about file changes.** Include paths, describe changes at function/method level, use code blocks.
- **Every phase must be independently testable.** System works after each phase, even if incomplete.
- **Separate verification into three tiers.** Automated (CLI commands, test suites), Agent-verifiable (browser checks, URL loads, visual confirmation — things the agent can do itself with browser automation, the command line, or connected tools), and Human-required (needs credentials, involves risk, requires subjective judgment).

Use this template:

```markdown
# [Feature/Task Name] — Implementation Plan

## Overview
[2-3 sentences: what we're building and why. Reference the task definition.]

## Decision Log

### Approach Selected
[Chosen approach and WHY. Reference specific research findings.]

### Build vs. Reuse Decisions
| Decision | Choice | Reasoning |
|----------|--------|-----------|
| [e.g., "How to display queue data"] | [e.g., "Extend ReportBuilder"] | [e.g., "Already handles pagination, filtering, export. Used by 4 features."] |

### Alternatives Considered
- **[Alternative]** — Not chosen because [reason].

### Trade-offs Accepted
- [What we're giving up and why it's acceptable]

## Scope

### In Scope
- [Specific deliverable 1]
- [Specific deliverable 2]

### Explicitly Out of Scope
- [Thing that seems related but is NOT part of this task]
- [Future enhancement deliberately deferred]

## Current State
[What exists now, from the research document. Key file:line references.]

## Desired End State
[System after plan is complete. Behavior changes. What's different for the user.]

---

## Phase 1: [Descriptive Name]

### What This Phase Accomplishes
[1-2 sentences: what's different after this phase]

### Changes Required

#### 1. [Component/File Group]
**File**: `path/to/file.ext`
**What changes**: [Modification at function/method level]

\`\`\`[language]
// New or modified code
\`\`\`

**Why**: [Reasoning, referencing research findings or codebase patterns]

### Verification

#### Automated (CLI commands, test suites):
- [ ] `[command]` — [what it verifies]

#### Agent-Verifiable (the agent checks via browser automation, the command line, or connected tools):
- [ ] [Browser check, URL load, visual confirmation, API response check, etc.]

#### Human-Required (needs credentials, involves risk, or requires subjective judgment):
- [ ] [What to check and expected behavior]

**PAUSE: Complete all automated and agent-verifiable checks. Only pause for human confirmation if there are human-required items remaining. Most phases should have NO human-required items — classify a check as human-required only when the agent genuinely cannot verify it (missing credentials, real-world risk, subjective judgment), never as a default "review this phase" gate. An empty Human-Required section means execution flows straight into the next phase.**

---

## Phase 2: [Descriptive Name]
[Same structure as Phase 1]

---

## Testing Strategy

### Unit Tests
- [What to test, which files, key edge cases]

### Integration Tests
- [End-to-end scenarios to cover]

### Manual Testing Steps
1. [Step with expected result]

## Migration & Rollback

### Migration Steps
[Database changes, data transformations, config updates if applicable]

### Rollback Plan
[How to reverse this. Be specific.]

## Performance Considerations
[Performance implications from the research. Load expectations, query complexity, caching.]

## References
- Task definition: [path or reference]
- Research document: `research-codebase.md`
- Key files: [important file references from research]
```

### Step 4b: Attack the plan before presenting it

Before Step 5, run one adversarial pass over what you just wrote. You are looking for the class of defect that survives your own drafting because you wrote it — not for typos.

Check, at minimum:

- **Against the task definition's Reported Issue and Open Questions, line by line.** Open the task definition and confirm the plan actually resolves what was reported and that every Open Question was either answered by research or consciously carried forward. A reported symptom the plan silently ignores is the highest-value find here. (If the task definition states explicit success criteria, check those too.)
- **Contradictions with the input documents.** If the plan deviates from the task definition or research (a dropped requirement, a changed format, a different predicate), either fix the plan or amend the source doc with a dated note — never leave the two disagreeing. The next stage will read whichever one you didn't update.
- **Did Out of Scope just remove the screen? Then rewrite the definition's `User path` line.** If the definition says `User path: yes — <someone opens a screen and does X>` and this plan puts that screen out of scope (another developer builds it, a later phase, "UI ships separately"), the definition is now wrong for QA: change it to `User path: backend — <METHOD /path> does <outcome>; screen: ships separately (<who>)` with a dated note, and say so in the plan's Scope section. QA walks whatever that line says; left as `yes`, it records a walk of a page the ticket does not ship and pairs that sentence with PASS. (In one real case, the plan handed the screen to another developer, the line stayed `yes`, and the "walk" was a scripted request against a table with no rows.)
- **Every limit the research names is in the plan, as a constraint or as a stated exception.** List the limits research recorded ("X needs its own Y", "does not hold past N", "only works when…") and find each one in the plan: either a constraint a phase enforces and a check measures, or a Decision Log line saying the plan goes past it and why that is safe. A limit that appears in research and nowhere in the plan is a defect the build will rediscover. (In one real case, an animation rig: research said bends past about 90° need their own drawn pose; the plan staged the gesture as a 90° bend, it passed 28 of 28 checks, and the user failed it on sight. The fix was the drawing the research had named.)
- **Every "fall back to X" branch.** Ask what state the system is in when that branch fires, and whether the fallback is safe *there*. Fallbacks are written for the boring case and fire in the interesting one.
- **Claims about the existing system you asserted rather than verified.** Anything you wrote from memory of the research rather than from the research text or the code.
- **Bug tasks: repro bookends.** Phase 1 reproduces the bug (or re-confirms an upstream Repro Verdict) and the final phase re-runs that repro against the fix. If either end is missing, the plan can't prove the bug existed or that it's gone. If a Repro Verdict exists, confirm the plan actually consumed it — a CONFIRMED verdict with a from-scratch discovery Phase 1, or a NOT REPRODUCED verdict with no Step-1 decision point, means the plan ignored its input.

Report what the pass found alongside the plan in Step 5 — including "nothing" if that's the honest answer. Findings that change the design go into the Decision Log with their reasoning, not into a footnote.

> Origin: a plan treated blocked sends purely as an exclusion, so a turn whose only event was a blocked send produced no record and fell back to the model's own prose — reintroducing the exact failure the project existed to fix, on its highest-risk turn. It survived the write-up and was caught only by a separately-requested review.

### Step 5: Review & Iterate

After writing the plan, present it:

> I've written the implementation plan to `implementation-plan.md`.
> Key decisions: [brief summary of each]
> Areas I'd especially like your review on: [less confident areas]
> Does this look right?

Iterate based on feedback. Be ready to adjust phasing, revisit decisions, add edge cases, or tighten scope.

## Unattended mode

**When:** the invocation says unattended — a scheduled run, or a task the user asked to have taken
start to finish with no further questions. The attended path above is unchanged; this section
replaces only its human touchpoints.

**Decisions that always stay with the user**, even here: spending money, touching production data,
sending anything to another person, destructive operations, merging and deploying, and any decision
the definition's `## Decisions delegated` reserves to the user.

- **Steps 1–3: no pauses.** At every point where the skill would ask, take your recommended answer
  and write one line in `## Decisions taken` (placed after the title and the approval line):
  `<n>. **<fork>** → <choice> — <why> (<source file:line>)`. A fork that is one of the decisions that
  always stay with the user is never taken: it goes in the report under "Needs the user".
- **Step 2's gate results** are written into the plan (`## Validation gates`) instead of presented.
- **Verification tiers:** Human-Required is allowed only for the decisions that always stay with the
  user (a missing credential is an access problem to raise before execution starts, not a plan
  phase); everything else is Automated or Agent-Verifiable. **Merge/deploy approval, any production
  deploy command, and any check against the production target never go in a numbered phase** (the
  executor runs every numbered phase): they go in a trailing `## After READY` section that the
  executor never runs.
- **Step 4b is replaced by a separate adversarial reviewer:** if your tool supports sub-agents, spawn
  one and wait for it; otherwise do the pass yourself as a separate, fresh read. Give it the
  definition, research and plan, and have it return
  `BLOCKERS: <n>` plus a numbered list — a phase that cannot verify itself, a decision
  contradicting the definition, a path that reintroduces a question to the user, a missed file the
  research names, a wrong file:line. n > 0 → fix and re-review once. Record at the top:
  `## Approval: adversarial review round N — 0 blockers` (+ the findings fixed, one line each).
  Still > 0 after round 2 → amend every remaining blocker in the plan, then record
  `## Approval: adversarial review round 2 — <n> blockers, all amended (review cap)` with the
  amendments listed one line each. This is **not** a "Needs the user" item and not a stop:
  execution proceeds and the task's verifiable outcome is the validator. "Needs the user" only when
  a blocker cannot be amended without one of the decisions that always stay with the user (money,
  production data, outbound messages, destructive operations) — then
  `## Approval: NOT GIVEN — round 2, <n> blockers`, that blocker under "Needs the user".
- **Step 5:** no "Does this look right?" — the report is: plan path, phase list, decisions taken,
  the approval line, Needs the user (or "none").
- Write location unchanged.

## Planning Principles

1. **Decisions must be justified.** Every choice references a research finding, codebase pattern, or user input. If you can't justify it, ask the user.
2. **No open questions in the final plan.** Unresolved items → ask the user. The plan must be complete and actionable.
3. **Follow the codebase's patterns.** Default to consistency with established patterns unless there's a strong, documented reason to diverge.
4. **Phases must be independently stable.** System works after any phase completes. No broken intermediate states.
5. **Prefer extending over inventing.** If research surfaced an existing system that can serve the task, default to extending it. Justify either choice.
6. **Be explicit about what you're NOT doing.** Scope boundaries prevent plans from ballooning.
7. **Never reject an alternative from a binary framing.** Before writing "rejected: X", name at least one middle option between X and the chosen design — there usually is one, and it is usually cheaper. (Origin: "diff-only vs. full checkout" hid the option of reading files through the code host's API, which would have deleted the container entirely.)
