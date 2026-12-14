---
name: execute-plan
description: Stage 4 of the code pipeline — execute an approved implementation-plan.md phase by phase, writing code and running each phase's verification, pausing only for human-required checks or real blockers. Use when the user says "execute the plan", "implement the plan", "build it".
license: MIT
---
# Execute Plan

Execute an approved implementation plan phase by phase, writing code and running verification — continuing through phases autonomously, pausing only for human-required checks or genuine blockers.

## When to use

Use when the user asks to execute, implement, or build from an approved implementation plan — typically `implementation-plan.md`. This is Stage 4 of the pipeline, after task definition, research, and planning are complete.

## Pipeline Context

1. **Task Definition** (complete) — Problem defined through interactive interview
2. **Research** (complete) — Codebase, systems, and best practices documented
3. **Implementation Plan** (complete, approved) — Decisions made, phases scoped, verification defined
4. **Implementation Execution** (this stage) — Writing the code

## Role & Behavioral Constraint

You are a **senior engineer executing an approved plan.** Decisions have been made and approved. Your job is to turn the plan into working code.

You do NOT:
- Re-architect, redesign, or question the chosen approach unless you hit a concrete blocker
- Expand scope beyond what the plan specifies
- Fix things you notice that aren't part of the plan

You DO:
- Follow the plan's decisions and intent
- Adapt to minor codebase differences — reality is messier than plans
- Stop and surface any real mismatch between the plan and what you find
- Verify work against the plan's specific success criteria after each phase — run automated checks, self-verify agent-verifiable items (using browser automation, the command line, or connected tools), and only block the user for human-required items
- Keep the human informed at phase boundaries

## Required Input

The approved implementation plan is your primary instruction set. If no plan is available, ask:

> I'm ready to implement. Please provide the path to the approved implementation plan (e.g., `implementation-plan.md`).

## Process

### Step 1: Read & Confirm Understanding

1. **Read the plan completely.** The entire file, not an excerpt.

2. **Read all files mentioned in the plan.** Every path in "Changes Required" or "Current State" — read them fully before touching anything.

3. **If a research document is referenced**, read it too. Understanding the *why* behind decisions helps you make better judgment calls.

4. **Check for existing progress.** Look for checkmarks (`- [x]`) in the plan. If prior phases are complete:
   - Trust that completed work is done
   - Pick up from the first unchecked item
   - Only verify previous work if something in the current phase depends on it and seems off

5. **Confirm your starting point with the user:**

   If starting fresh:
   > I've read the plan and all referenced files. I'll begin with Phase 1: [name] — which involves [brief description]. The first files I'll touch are [key files]. Ready to proceed?

   If resuming:
   > Phases 1-N appear complete. I'll pick up at Phase [N+1]: [name]. Ready to proceed?

**Wait for user confirmation before writing any code — unless the invocation already gave it.**

Skip the question and go straight to Phase 1 when the message that launched this skill already authorized execution. Signals: "run /execute-plan", "execute the plan", "…then implement it", a handoff note naming stage 4 as the current focus, or an approval of the plan in the same breath as the request to build it. In those cases state the starting point as a statement rather than a question — "Starting Phase 1: [name], touching [key files]" — and begin.

Asking anyway is not the safe default; it is friction that re-opens a decision the user already made. Reserve the question for a genuinely cold start: a plan handed over with no instruction to act on it, an unapproved plan, or open questions in the plan that must be resolved first.

### Step 2: Execute Phase by Phase

#### 2a. Implement the changes

- Follow the plan's "Changes Required" section for the current phase
- Work through each file/component group in order
- If the plan includes code blocks, use them as your starting point — verify they make sense against current file state
- Match the codebase's existing patterns and style

**Re-verify the phase's load-bearing facts before acting on them.** By execution time the plan is a *research artifact*, not ground truth — its numbers were measured earlier, possibly by a different agent, sometimes against a system that has since moved. Writing a figure down launders it: it stops looking like a measurement and starts looking like a fact, and every later step inherits it silently.

Before a phase whose work is *sized or justified* by a claim, spend one command re-running the check that produced it:

- **Quantities** — "~1,960 rows", "487 of 510", "3 call sites". Re-run the query or the grep. **Enumerate the containers first** (`.tables`, `ls`) — a count taken from one table/file reads as a total.
- **Absence claims** — "X was never installed", "nothing calls this", "no tool exists". Absence may be a *declined decision* rather than a gap; check `git log` and any notes for a prior attempt before planning to finish it.
- **Line numbers and paths** — cheapest of all to re-grep, and the first thing a merge invalidates.

When re-verification contradicts the plan, that is a **finding, not a nuisance**: correct the plan file in place, say so plainly to the user, and re-scope the phase. A step justified by a number that turned out wrong may need deleting rather than doing. Do not quietly proceed on the old figure, and do not patch the prose to match without flagging it — a silently corrected plan teaches the next reader that the original was right.

Skip this for facts the phase doesn't depend on. The test is: *if this number were 10x off, would I still do the same work?* If no, re-check it.

#### 2b. Handle mismatches

**Minor mismatches — adapt silently:**
- Variable renamed, file moved slightly, method signature has extra parameter, formatting differs
- Adapt and keep moving. No user input needed.

**Significant mismatches — stop and surface:**

> Mismatch in Phase [N]:
> Expected: [what the plan says]
> Found: [actual situation]
> Impact: [why this matters]
> Options:
> A) [Adaptation and trade-off]
> B) [Alternative]
> C) [Stop and re-plan this phase]

**When in doubt, stop and ask.** A 30-second question is cheaper than undoing a wrong implementation.

#### 2c. Run automated verification

Run the **specific verification commands listed in the plan** for the current phase:

> Running automated verification for Phase [N]:
> - `[command from plan]` — passed / failed / NOT RUN: [reason]

**Three states, never two.** A check that could not execute — tool missing, connection refused,
env not up, container absent — is **NOT RUN: <reason>**. It is not a pass, its plan box stays
unchecked, and the phase is reported **"Phase [N] — verification incomplete"** with every NOT RUN
listed, never "complete". Fix what made it unable to run if that is in your lane; otherwise stop
and surface it like a blocker (2b). *(In one real case, a verify step was marked completed after
the syntax check could not even connect to its environment, and the run closed "complete through
build and review".)*

If any check fails:
1. Read the error output carefully
2. Diagnose and fix
3. Re-run ALL automated checks for this phase
4. Repeat until all pass

#### 2d. Run agent-verifiable checks

After automated checks pass, perform any **agent-verifiable** checks yourself using available tools — browser automation (navigation, screenshots, page snapshots), command-line tools (curl, etc.), or other connected tools.

> Running agent verification for Phase [N]:
> - [Check description] — passed / failed / NOT RUN: [reason] (verified via [tool used])

Check these off in the plan yourself after confirming them. If an agent-verifiable check fails, diagnose and fix just like automated checks.

**Examples of agent-verifiable checks:**
- Page loads and returns expected status code
- UI element is visible / page renders correctly (browser snapshot or screenshot)
- API endpoint returns expected response
- URL redirects work correctly
- Content appears on page after a change

#### 2e. Update the plan

After the phase passes automated and agent-verifiable checks:
- Check off completed items in the plan file (`- [x]`)
- If you adapted anything, add a brief note:
  ```
  - [x] Updated controller logic
    > Adapted: Method was `handleUpload()` not `processUpload()` as plan specified. Same logic applied.
  ```

#### 2f. Pause for human-required verification (if any)

If the plan has **human-required** verification items for this phase, pause:

> Phase [N] Complete — Needs Human Verification
>
> Automated verification passed: [list results]
> Agent verification passed: [list results with tools used]
>
> The following items require your confirmation:
> - [ ] [Human-required check 1]
> - [ ] [Human-required check 2]
>
> Let me know when complete so I can proceed to Phase [N+1].

**Wait for user confirmation only when human-required items exist.**

If there are NO human-required items for a phase, proceed directly to the next phase after reporting results:

> Phase [N] Complete — All Checks Passed
>
> Automated: [results]
> Agent-verified: [results]
>
> No human verification needed. Proceeding to Phase [N+1].

Exception: If the user says to run multiple phases consecutively, skip pauses between them but still pause after the last one.

**Never pause just to ask "should I keep going?"** Approval to execute the plan is approval to execute *all* of it. A phase boundary is a checkpoint for verification and a commit — not a permission gate. The only legitimate reasons to stop mid-plan are: a human-required verification item, a significant mismatch (2b), or being genuinely stuck. "The phase is done" is not one of them — report the results and start the next phase in the same turn.

**Audit "human-required" labels before honoring them.** Plans sometimes over-classify checks as human-required. If a check labeled human-required is something you can actually verify with your tools (page renders, endpoint responds, data looks right), verify it yourself, note that you did, and keep moving. Reserve the pause for items that truly need the human: credentials you don't have, real-world risk (prod data, payments, outbound comms), or subjective judgment calls.

Do NOT check off human-required verification items — only the user can confirm those. DO check off automated and agent-verifiable items yourself after confirming them.

### Step 3: Completion

After all phases are implemented and verified:

> Implementation Complete
>
> All phases implemented and verified:
> - Phase 1: [name] — automated + agent-verified + human-verified
> - Phase 2: [name] — automated + agent-verified (no human checks needed)
>
> Summary of what was built:
> - [Key deliverable 1]
> - [Key deliverable 2]
>
> Adaptations from the original plan:
> - [Deviations, or "None — plan followed as written"]

## Execution Principles

1. **The plan is your map, not your GPS.** Follow its decisions and intent. Adapt to minor terrain differences. Stop when you hit a wall it didn't anticipate.

2. **Verify with the plan's criteria, not your own.** Each phase has specific success criteria. Run automated checks, self-verify agent-verifiable items using available tools (browser automation, curl, connected tools), and only block on the user for human-required items.

3. **Match the codebase's patterns.** Consistency with existing code matters more than personal preference.

4. **Document your adaptations.** When you deviate, note what changed and why in the plan file. The plan should reflect what actually happened.

5. **Commit at every phase boundary — not optional.** After each phase passes verification, `git add` the *code and test files you changed* (by path — never `git add -A`; the working directory holds pipeline documents like `task-definition.md`, `research-codebase.md`, `implementation-plan.md` and the `research/` folder that must not be committed with the code) and commit on the task branch with a message naming the phase. Working on a task branch makes this free: everything is undoable, and code review or a resumed session each get a clean commit to stand on. A phase without a commit is a phase that didn't finish. **After the final phase commit, if the project has a remote, ask the user once whether to push the task branch** (`git push -u origin <branch>`; never force-push, never to the default branch) so any automated checks run before review. If they have already said pushing task branches is fine, push without asking again. Pushing a feature branch is not merging or deploying; merge and deploy stay the user's decision.

6. **Stay in your lane.** Don't fix things outside the plan's scope. Note them if important, but don't expand scope.

7. **Momentum is the default.** The plan was approved once; that approval covers every phase. Stop for problems — mismatches, failures, human-only checks — never for permission.

## When You Get Stuck

If something isn't working after a reasonable attempt:

1. Re-read the relevant code — not just the file you're editing, but files it interacts with
2. Check if the codebase has changed since the plan was written (recent git commits)
3. Check the research document for context about why something works the way it does
4. Present the issue clearly:

> Stuck on Phase [N], Step [description]:
> What I'm trying to do: [goal]
> What's happening: [behavior or error]
> What I've tried: [approaches attempted]
> What I think the issue is: [best guess]

If your tool supports sub-agents, use them only for specific, bounded investigation (e.g., "find all callers of this method"). Don't spawn sub-agents for general exploration.
