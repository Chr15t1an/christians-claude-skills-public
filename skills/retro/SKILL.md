---
name: retro
description: Look back over the session for friction and turn it into concrete improvements — skill updates, new runbooks/docs, and durable memories — proposed as a numbered list and applied only on approval. Use when the user says "retro", "what can we improve", "what should we do differently next time", "any skills need updating", or wants to capture lessons so the same friction doesn't recur.
license: MIT
---

# Retro

Review the session for friction and convert it into concrete, systematized improvements — so the same problem never costs time twice.

**Lens: meta.** Look at *how the work went* and what should change — not at what state the work is in, and not at a record of what happened.

**Authority: propose, then apply on approval.** Never auto-apply. Approval is per-item, per-session — but it is *complete*: once the user names the numbers ("do 1, 3"), that authorizes every step needed to lock those items in — the edits, any install or sync step your skills setup needs, **and the local commits**. Do not come back with "want me to commit?" or any other follow-up question. The retro should be exactly two turns: the proposal, then the full application.

## Workflow

### Step 1: Scan the session for friction
Look for the signals — dig to root cause, not just the symptom:
- Repeated manual explanations (something the user had to say more than once → a skill or memory should carry it).
- Commands that failed before they succeeded (the working form should be captured).
- Context that had to be rediscovered (missing doc/runbook).
- Skills that triggered wrong, triggered when they shouldn't have, or didn't exist.
- Decisions re-litigated because they weren't written down.
- Manual rituals that could be a skill.

### Step 2: Build the proposal list
Number every item. Tag each with its remedy type:

- **Skill update** — name the exact skill file + the specific edit (e.g. "add trigger phrase X to `skills/tldr/SKILL.md`").
- **New runbook / doc** — target folder + proposed path, routed by audience (your own working notes → your notes or docs folder, if you keep one; docs the whole team relies on → the team's shared docs).
- **Memory** — a durable preference or fact that your agent tool loads in future sessions (its memory or instructions file — one short entry per fact). **Decide global vs. project, and say which.**

  | | Global | Project |
  |---|---|---|
  | Write to | your agent tool's user-level memory or instructions file (the one it loads in every project) | the project's own memory or instructions file |
  | About | the user, the machine, a tool, a convention | one codebase |
  | Test | would it help in an unrelated repo? | no |
  | Examples | "prefers dense bullets"; "`log` is shadowed in `~/.zshrc`"; "gitignore the browser tool's output folder before browser work" | "this codebase's tree-walk function is O(n²)" |

  Many agent tools scope memory per project, so a global fact written into whichever repo happened to be open is invisible everywhere else — and cross-project lessons (a flaky tool, a deploy quirk, a command that needs a flag) are exactly what retro produces. Put a global fact where every project loads it, and check that it is actually live there: if your setup needs an install or sync step to publish it, a global memory that has not been through that step is not live anywhere.

  When unsure, choose project-scoped — a missing global memory costs one rediscovery, a wrong one applies bad advice in every repo.
- **One-off** — worth noting but not worth systematizing; say *why* it's a one-off so it isn't reconsidered forever.

Present as a numbered list. The user approves by number ("do 1, 3, 4").

### Step 3: Apply approved items only
For each approved number:
- **Skill update** → edit the named skill file directly (the source copy, if your skills are installed from a repo).
- **New runbook/doc** → scan the target folder, propose a path, match the style of what is already there, then write it.
- **Memory** → *project*: write the entry into the project's memory or instructions file. *Global*: write it into the user-level one, then run whatever install or sync step your setup uses.

Skip everything not approved.

### Step 3b: Lock it in — commit in the same turn
Approved means approved **through the commit**. An applied-but-uncommitted retro item is one cleanup away from gone. After applying all approved items:

- **Skills kept in a git repo** (skill edits + global memories stored there): run any install or sync step first, then `git add` **only the files this retro touched** — never `-A` — and commit, matching the repo's `git log --oneline -5` convention. Local only, no push.
- **Your own notes or docs folder, if it is a git repo**: commit only the files you wrote, same convention. A new runbook goes with the other runbooks or how-tos, and is added to an existing doc before a new one is created. Local only, no push.
- **Unversioned memory files**: nothing to commit; say so.
- **Shared team docs**: the one exception — docs other people rely on keep their review step; write, report the path, ask before committing.

Report one line per approved item: what changed, file path, commit hash (or "nothing to commit"). Mention commits are unpushed. The retro is not done until every approved item is applied *and* committed.

## Boundary — identify, don't rebuild
Retro *identifies* what needs to change. **Creating a brand-new skill** or a **deep skill rewrite** is its own piece of work: propose it here ("we need a skill for X") and build it in a separate, dedicated pass (with a skill-authoring skill, if your tool has one) rather than hand-authoring it inside the retro.

## Edge Cases
- **Smooth session, little friction:** say so. List the 1-2 genuine improvements or state there are none — don't manufacture busywork.
- **Improvement spans multiple sessions:** if the same friction keeps recurring, flag it as higher priority and prefer a durable fix (skill/memory) over a one-off note.
- **User approves everything:** apply in a sensible order (memories and skill edits first — they're cheap and local; docs last).

## Example Usage
**User says:** "Quick retro — what should we improve?"
**Agent produces:**
> 1. **[Skill update]** `skills/<name>/SKILL.md` — the routing rule needed a real-repo check; add a note that both docs folders hold content on the same product, split by audience. *(root cause: plan assumed topic-based routing)*
> 2. **[Memory]** The user prefers audience-based doc routing — worth remembering so it isn't re-derived.
> 3. **[New runbook]** `<notes-folder>/runbooks/` — the end-of-session ritual we did could be a runbook.
> 4. **[One-off]** The web search for retro prior-art was low-yield — not worth changing anything.
>
> Approve by number.

**User:** "1 and 2."
**Agent:** edits the skill file, writes the global memory, runs any install or sync step, commits both where they are versioned, and reports paths + commit hash (unpushed) — all in that one turn, no follow-up questions. Skips 3 and 4.
