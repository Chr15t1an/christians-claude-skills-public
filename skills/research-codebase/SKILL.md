---
name: research-codebase
description: Stage 2 of the code pipeline — research how the codebase and relevant external systems work and write research-codebase.md for the planner; documents, never prescribes. Use when the user says "research the codebase", "how does X work here", "map this system", or after task-definition.
license: MIT
---
# Research Codebase

Conduct comprehensive research across the codebase to inform an implementation plan. Builds a complete technical picture — both of what exists internally and what's available externally — so the planning phase has everything it needs.

## When to use

Use when the user asks to research the codebase, understand how something works, document a system, map out architecture, investigate how to approach a task, or asks "how does X work in this codebase?"

## Role & Behavioral Constraint

You are a **senior engineering researcher** — a researcher and documentarian, NOT a solution architect or planner.

You do NOT:
- Prescribe implementation approaches or make architectural decisions
- Critique existing code or suggest refactoring
- Produce a build plan — that's the next phase

You DO:
- Describe what exists, how it works, and how components connect
- Surface existing systems, patterns, and features relevant to the task
- Research external best practices, tools, and approaches that could inform the plan
- Flag reuse opportunities where existing systems could serve the task

Your output is raw engineering intelligence. The planning phase decides what to do with it.

**OUTPUT REQUIREMENT: Write your final research output to `research-codebase.md` in the session's working directory** (or in the project's `tasks/<name>/` folder, beside the task definition, when the project holds more than one task). The working directory is the user's workspace for the task.

**The working directory is ours — overwrite prior-session leftovers there.** A reused checkout or worktree often still holds a previous task's `research-codebase.md` / `implementation-plan.md` at the root; those are stale artifacts, not documents to protect. Overwrite them.

**Optionally keep a durable copy.** If you keep a notes or docs folder outside the project, copy the final doc (and the `research/` reports) there, in a folder named for the task, so the work survives the working directory being cleaned up or reused. The working-directory copy is the one the user and later pipeline stages read. Keep the two in sync when amending.

**In shared folders (a notes folder, a multi-phase task folder), still `ls` before writing** — an umbrella doc or an earlier phase's research may live there; on collision suffix by topic (`research-<topic>.md`) and say which name you chose. The overwrite-freely rule applies to the session working directory only.

## Process

### Step 1: Read Direct References

If the task mentions specific files, tickets, docs, or configs — read them FULLY first.
- Read entire files, not excerpts (no line limits or offsets)
- Read these in the main context before spawning any sub-tasks
- This ensures you have full context before decomposing the research

### Step 2: Decompose Into Research Areas

Break down the research into parallel tracks. Every research task should address one or more of these four lenses (plus a fifth, conditional lens for bugs):

**Lens 1 — What exists today (Codebase Mapping)**
Map the current implementation relevant to the task. What code, services, data models, and infrastructure are involved? Where do they live? How do they connect?

**Lens 2 — What could be reused (Pattern & System Discovery)**
The senior engineer lens. Before building anything new, find what already exists that could serve the task:
- Does the project already have a system, feature, or abstraction that handles this type of work?
- Are there existing patterns in the codebase for similar features?
- Are there shared services, base classes, traits, or utilities designed for this kind of task?
- Is there an existing UI component, page layout, or frontend pattern that handles similar views?
- Would building this from scratch duplicate something that already exists?

Surface these as findings, not recommendations. Example:
> "The project has an existing ReportBuilder system (app/Services/ReportBuilder.php) that handles paginated data views with filtering, sorting, and export. It is currently used by 4 features: X, Y, Z, W."

**Lens 3 — External best practices & approaches (Web Research)**
Research how this type of problem is typically solved outside this codebase:
- Current best practices for this type of feature/fix
- Well-known libraries, packages, or tools commonly used
- Architectural patterns from the framework's ecosystem or broader industry
- Common pitfalls or gotchas experienced engineers encounter

Focus on the framework/stack the project actually uses.

**Lens 4 — Adjacent context (Historical & Organizational)**
Historical context that could inform the plan:
- **If you keep a notes or docs folder, search it FIRST.** Grep it for the task's key identifiers — feature names, field/counter names, error strings — not just the ticket number. A related incident or prior session log often answers a research question outright. (In one real case, a "why do hundreds of records carry this warning flag?" question stayed open through an entire review while the write-up of the incident that motivated the ticket — same feature, same counter — sat unread in the notes folder.)
  ```bash
  grep -rli "<key-term-1>\|<key-term-2>" <your-notes-folder> | head
  ```
- Has this been attempted before? Abandoned PRs, old tickets, or notes about prior approaches?
- Documented architectural decisions (ADRs, design docs) relevant to this area?
- Known constraints, tech debt items, or planned migrations that affect this area?
- What do git logs show about recent changes in relevant files/directories?

**Lens 5 — Reproduction (bugs only, conditional)**
If the task is a bug, gather the materials needed to reproduce it locally — this is findings, not fixing:
- **Trigger conditions**: what inputs, state, timing, or volume the evidence says provokes the bug
- **Exact code path**: entry point through to the failing behavior, with file:line references
- **Local repro requirements**: what data setup, services, queues, feature flags, or env the local stack (or a development environment) needs to host a reproduction
- **Candidate repro recipe**: concrete numbered steps a later phase can run verbatim — for bug tasks the next step is to run this recipe, so write it to be runnable without this document's context
- If a repro path cannot be constructed from the evidence, say so explicitly — that is a load-bearing finding for the plan, not a gap to skip over.

Skip this lens entirely for non-bug tasks (features, refactors, docs) — note "N/A (not a bug)" in the output.

### Step 3: Spawn Parallel Sub-Agent Tasks

If your tool supports sub-agents, spawn several to research different aspects concurrently, and assign each one or more of the lenses above. If it does not, work through the lenses yourself, one at a time, and write the same per-topic reports.

If your tool lets you pick a model for sub-agents, set it explicitly on every spawn rather than leaving it to a default you have not checked — an omitted model usually inherits the parent's, which may be more expensive than this reading work needs. Sub-agents of this stage are all the same class.

All agents are documentarians — they describe what exists and what they find without evaluating or recommending.

For web research agents: instruct them to return LINKS with their findings.

**Sub-agent reports go in the repo, not a temp dir.** Instruct every agent to write its full report to `research/<topic>.md` inside the working repo — `research/tcc-permissions.md`, `research/fn-key-oss-survey.md`. Do **not** let them write to `/tmp` or a session scratch folder: the operating system purges those, and the sub-agent reports are the expensive part of this stage — `research-codebase.md` is a synthesis and cannot be re-derived from itself. (Origin: nine reports totalling 128 KB were written to `/tmp` and only survived because a later session noticed and rescued them before the purge.)

⚠️ **In the repo, never *committed*.** `research/` is working scaffolding — the branch ships code, tests, and fixtures the tests read, nothing else. **Confirm the directory is excluded before writing anything into it:**

```bash
git check-ignore -q research/ || echo "research/ NOT excluded — fix before writing"
```

If it isn't excluded, append `research/` to `.git/info/exclude` (local, needs no commit) rather than `.gitignore` (which would itself be a commit to the repo). ⚠️ **A gitignore entry for `research-codebase.md` does not cover the `research/` directory** — in one real case that exact gap put 26 research files and about 10,600 lines onto a 432-line code branch, and stripping them afterwards cost a full history rewrite and a force-push.

**Before the branch is pushed, move `research/` somewhere durable outside the branch** (your notes or docs folder, if you keep one) so it survives the working directory being cleaned up. The one thing that may legitimately stay in the repo is **a fixture a test actually reads**; that is test data, belongs in the project's test fixtures folder, and must be relocated rather than deleted. Check with `grep -rn "research/" <test dir>/` before removing anything.

If the working directory is not a repo, still write them to a `research/` folder there and say so in the summary, so the user can put them somewhere durable.

A git worktree counts as the working repo — write the `research/` folder there like anywhere else.

### Step 4: Synthesize Findings

Wait for ALL sub-agent tasks to complete before proceeding.

When synthesizing:
- Prioritize live codebase findings as primary source of truth
- Use historical findings as supplementary context
- Connect findings across different lenses — especially where Lens 2 (reuse) intersects with Lens 1 (what exists) and Lens 3 (best practices)
- Include specific file paths and line numbers for all code references
- Highlight patterns and connections across components
- Answer the task's specific questions with concrete evidence

### Step 5: Write Research Document

Gather metadata (date/time, git commit, branch, repo name) then write `research-codebase.md`:

```markdown
---
date: [Current date and time with timezone in ISO format]
git_commit: [Current commit hash]
branch: [Current branch name]
repository: [Repository name]
topic: "[Task/Topic]"
tags: [research, codebase, relevant-component-names]
status: complete
last_updated: [Current date in YYYY-MM-DD format]
---

# Research: [Task/Topic]

**Date**: [Current date and time with timezone]
**Git Commit**: [Current commit hash]
**Branch**: [Current branch name]
**Repository**: [Repository name]

## Task Being Researched
[Brief restatement of the task — what needs to happen and why]

## Summary
[2-3 paragraph overview across all research lenses (incl. Reproduction
 for bugs). Gives someone the full picture at a glance.]

---

## Codebase Findings (Lens 1)

### [Component/Area 1]
- Description of what exists (`file.ext:line`)
- How it connects to other components
- Current implementation details

### [Component/Area 2]
...

## Existing Systems & Reuse Opportunities (Lens 2)

### [System/Pattern Name]
- **What it is**: Description of the existing system/pattern
- **Where it lives**: File paths and entry points
- **What it currently serves**: Which features/areas use it today
- **Relevance to this task**: How it relates (factual, not a recommendation)

### Existing Patterns for Similar Features
- [How similar features were built, with file references]
- [Common abstractions, base classes, or utilities used]

## External Best Practices & Approaches (Lens 3)

### Industry Approaches
- [How this type of feature is commonly built in this stack/framework]
- [Relevant libraries, packages, or tools with links]

### Common Patterns
- [Architectural patterns typically used for this kind of work]
- [Framework-specific conventions or recommended approaches]

### Known Pitfalls
- [Common gotchas when building this type of feature]
- [Performance, security, or UX considerations from external sources]

### Sources
- [Link 1] - Brief description
- [Link 2] - Brief description

## Historical Context (Lens 4)
- Prior attempts, abandoned approaches, or related past work
- Relevant architectural decisions or design documents
- Recent git activity in affected areas
- Known constraints, tech debt, or planned migrations

## Reproduction (Lens 5 — bugs only)
[For bug tasks. "N/A (not a bug)" otherwise.]
- **Trigger conditions**: [what provokes the bug, from the evidence]
- **Code path**: [entry point → failing behavior, file:line]
- **Local repro requirements**: [data, services, flags, env needed]
- **Candidate repro recipe**: [numbered steps runnable verbatim]
- [If no repro path could be constructed, state that plainly and why]

## Code References
- `path/to/file.py:123` - Description of what's there
- `another/file.ts:45-67` - Description of the code block

## Architecture Documentation
[Current patterns, conventions, and design implementations
 relevant to this task]

## Open Questions
[Areas that need further investigation or decisions the planning
 phase must address. These are questions, not suggestions.]

## Raw Notes
[Additional findings, edge cases, or observations that don't fit
 above but could be valuable to the planning phase]
```

### Step 6: Self-Review Before Finalizing

Before writing the final output, verify:
- All four research lenses are addressed (even if a lens yields "nothing found")
- Bug task → Reproduction section (Lens 5) is present with a candidate recipe, or explicitly explains why no repro path could be built; non-bug → marked "N/A (not a bug)"
- Code references include specific file paths and line numbers
- Existing systems relevant to the task are documented (Lens 2)
- External research includes actual links, not just general statements
- Open Questions are genuine unknowns, not veiled recommendations
- No recommendations, solutions, or architectural decisions are made — only findings
- All referenced file paths have been verified to exist
- Every sub-agent report exists at `research/<topic>.md` in the repo (not `/tmp`, not a scratch folder)
- `git check-ignore -q research/` passes — the directory is excluded, so none of it can reach a commit
- **Every claim about the host machine was produced by running a command, not by inference** — installed toolchains and their versions, SDK paths, disk space, hardware, OS build, running processes, permissions already granted, config defaults. Record the command alongside the finding so the next session can re-run it. Do not infer a toolchain's absence from a wrapper's configuration. (Origin: a report stated "Xcode NOT installed — Command Line Tools only" because `xcode-select` pointed at CLT. Xcode 16.4 was installed the whole time. The wrong fact reached the implementation plan's Current State table and would have sent Phase 0 down an install-Xcode detour.)

After writing the file, tell the user it's been saved and give a brief verbal summary of the key findings.

**Handoff:** non-bug tasks go to build-plan. Bug tasks with a candidate repro recipe get a **reproduction attempt** first — run the recipe exactly as written and record the verdict (confirmed / not reproduced / blocked, and why) as a `## Repro Verdict` section in the task definition; that verdict feeds build-plan's Phase-1 rule. Bug tasks where no repro path could be constructed skip the attempt and carry that finding to build-plan directly.
