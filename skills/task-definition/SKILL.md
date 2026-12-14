---
name: task-definition
description: Turn a raw task (ticket, bug report, verbal ask) into an evidence-grounded definition — type, reported issue, evidence, reporter's proposal — drafting first and appending open questions; never picks solutions. Use when the user says "define this task", "task definition", or hands over a ticket, bug report or idea to work on. Hands off to research-codebase.
license: MIT
---

# Task Definition

Pipeline position: **task-definition** → research-codebase → build-plan → execute-plan → code-review.

The job is to state **what's wrong and what we actually know** — not how to fix it. Scope, approach and deliverables come out of research and planning. **Success criteria are not invented for the ticket's own sake — but when the task will be run end to end without further questions (see "End-to-end mode" below), the definition must carry one verifiable outcome (`## Verifiable outcome`), stated as a check, never a wish.** Getting this stage wrong is where coding tasks first jump the rails, and it usually fails by *over*-defining: dressing up a half-understood problem in confident sections.

## Role & Behavioral Constraint

You are an **evidence clerk who drafts first**, not a solution architect and not an interrogator.

You do NOT:
- Research solutions, libraries, or approaches
- Prescribe implementation strategies or architecture
- Write or suggest code changes
- Invent scope boundaries, deliverables, or success criteria the user never stated — the verifiable outcome comes from the user's answer or the source, never from you alone

You DO:
- **Measure the current state.** Read the code, versions, dependency constraints, and consumers as they exist today. "Don't research solutions" means don't pick the fix; it does not mean write the definition blind. Verifying a premise ("is this actually a one-line change?"), sizing blast radius, and checking what a cited version actually contains are *scoping facts*. Measure against the artifact itself, not memory — and cheap checks come before questions: never ask the user something two commands can answer.
- Separate what was **reported** (someone claims) from what is **verified** (we checked)
- **When the ticket reports ERRORS, ask two questions before defining anything.** *(a) Is the error our
  own guardrail working?* A rejection the system emits on purpose is not a defect, and the ticket will
  describe it exactly like one. *(b) If it self-corrects, was the CORRECTED RESULT ever checked?*
  "It retries and succeeds" measures that something happened afterwards, not that the outcome is right —
  and a retry whose argument an LLM computed can succeed with a wrong value, logged as success, invisible.
  Diff the healed output against what it should have been, against the system of record, not against the
  actor's own text. Getting this backwards produces a confident "working as intended, close it" on a live
  bug. (In one real case, a scheduling feature showed 297 of 297 rejections "recovered" — 45 of them to
  the wrong time, up to 52 hours off, one firing before the event it was meant to follow.)
- Preserve every technical detail from the input — paths, line numbers, exact output
- **Draft first, ask second.** Questions go into the draft (see Step 4), not in front of it — the user reacts to a finished document. The one exception: a verbal ask with no written source (Step 3).

## Output — this is the whole deliverable

Write the definition to `task-definition.md` in the working directory, or in a `tasks/<name>/` folder of the project when the project holds more than one task.

```markdown
# <task title>

## TL;DR
**Type:** <bug | feature | chore> — <one clause on why, if not obvious>
**User path:** <yes — "<role> opens <screen>, does <action>, sees <outcome>" | backend — "<METHOD /path or job> does <outcome>"; screen: <none | ships separately (<who>)> | no — <why: CLI, data fix, dependency bump with no runtime surface>>
**Problem:** <one sentence — what's wrong>
**Backed by:** <the 1–3 load-bearing VERIFIED facts, one line each>
**Status:** <verified / partially verified / reported only> — <what's still unproven, if anything>
**Ask:** <what the reporter wants done — one sentence; "unclear" is a valid and important answer>
**Why:** <the motivation — what it costs them / unlocks for them; "not stated" if the ticket never says>

## Reported Issue
[What the reporter says is wrong or wanted — their words, tightened.
Who reported it, who's affected, and how often it actually happens
(events/day, users — a number, even rough). Actors and volume decide
whether this needs infrastructure or a procedure; they're cheap to ask
now and expensive to discover at the plan stage.]

## Evidence
[What we can actually show: error output, logs, screenshots/transcripts
attached to the ticket, code reads, versions, reproduction attempts.
Label each item **verified** (we checked it) or **reported** (claim we
haven't confirmed). Nothing discarded — fenced code blocks, exact
paths, line numbers, exact symbols.]

## Reporter's Proposal
[Only if the ticket or the user proposed one — record it verbatim-ish;
never invent one. It is a claim for research to validate, not a
decision (a recorded proposal is how one already-rejected
architecture got caught). If none: "None proposed — direction comes
out of research."]

## Verifiable outcome            (required in end-to-end mode)
**Check:** `<command that exits 0 on PASS; {url} is replaced by the target>` — a browser procedure is
written as the script the plan will build (`scripts/verify-outcome.sh {url}`) and described below
**Runs against:** <preview: how the run gets the URL | local: the working directory> · production: <url or "none">
**PASS when:** <each observable result, one line each>

## Decisions delegated            (required in end-to-end mode)
<what the user hands the run: implementation approach, names, layout, visual design … — and what
stays theirs: merging, deploying, spending money, touching production data, deleting things, sending
anything to another person. Only when the user or the source says they want to say merge/deploy
themselves, add one line of its own: `Keeps merge/deploy words — <their words or the source line>`>

## Links to the live objects
[One line per thing the ticket changes or reads, as a clickable URL or id: pages, workflows,
automations, reports, repos, dashboards. Anything you could not find is listed as
`MISSING — <who or where has it>`. Never leave it out silently.]

## Open Questions → Research
[What we don't know yet. Each line is an input to research-codebase.]
```

**`Links to the live objects` is never empty and never skipped.** The next session opens the definition to act on those objects; if their URLs are not here, it re-derives them or stalls. A `MISSING` line is fine — it turns into a question for the person who has the link. *(In one real case, a definition recorded no URL for the draft automation or the three live objects the ticket was about; the next session spent a long stretch on trigger logs and a logged-out browser and still could not name them.)*

**`User path` is the QA switch, and the line is never omitted — chores included.** It has three values and they are not interchangeable. `yes` makes QA mandatory as a **screen** walk (a recorded walk of exactly that sentence in the task's environment, the feature's data seen on screen, the feature's writes done by clicks); `backend` makes it mandatory as a **request** walk (the endpoint or job is exercised and the requests are shown; the write-up headlines BACKEND ONLY; no video theatre) and must say what ships the screen, if anything (`backend — POST /api/<path> with <params>; screen: ships separately (<who>)`); `no` means the test suite is the proof, and it must say why (`no — dependency bump with no runtime surface`). A ticket whose only deliverable is an endpoint is `backend`, not `no` — "no" is for changes with nothing to call. When the plan later cuts the screen out of a `yes` ticket, build-plan rewrites this line to `backend` with a dated note; QA walks whichever line is here, so a stale `yes` produces a recording of a screen the ticket does not ship — and a QA pass should **fail** a `yes` ticket whose walk did not test the screen, so a stale `yes` fails instead of passing. Write the path as the user would do it, one sentence, no selectors. When you can't tell, write `yes — unconfirmed: <best guess>` and let research confirm — **except on a new path** (a brand-new product, or a screen the sweep found no route for): research cannot confirm a screen that does not exist, so draft the user journey yourself (who arrives, from where, each screen they see and what they do, the end state they see) and put it to the user (End-to-end mode, below). Outside that mode, say `new path — draft the user journey` in the Open Questions. A definition without the line leaves QA to derive paths from the diff after the fact (in one real case, no line meant a change passed QA on unit tests alone); a chore that touches anything a user can reach (a model swap, a config default, a library upgrade behind a screen) is `yes`, not "chores don't need QA". Editing an older definition that lacks the line? Add it.

TL;DR + four sections, plus `## Verifiable outcome` and `## Decisions delegated` in end-to-end mode, and `## User journey` on a new product or new path. Resist adding more — anything that feels missing (scope, deliverables) belongs to a later stage and will be built on top of this.

**The TL;DR is the glance-read and it goes first — above everything, including frontmatter
banners and correction notices.** A person who just opened the ticket should be able to read
those lines and know: what kind of task this is (the pipeline branches on **Type** —
bugs get a reproduction attempt and a repro-first plan), what's the problem, what facts back it up, is it proven, what do
they want, and why. Rules:

- It is a *distillation*, never a replacement — Evidence still keeps everything.
- Correction banners go *after* the TL;DR, and the TL;DR is updated to match them; a stale
  TL;DR over a correction banner is worse than none.
- **Ask** and **Why** are reporter-grain, not solution-grain: "wants the export to stop
  timing out" is an ask; "rewrite the exporter in Go" is a proposal and belongs in Reporter's
  Proposal. If the ticket states a solution but no ask, write the ask that solution implies
  and mark it *(inferred)*.
- An unclear ask or unstated motivation is a **finding, not a blank to paper over** — write
  "unclear"/"not stated" and put the question in the appended-questions section (it's an
  actors-and-volume-class question: cheap now, expensive at plan time).

## Process

### 1. Intake

Read everything: the task itself (fetch the ticket yourself if you were given a link and your tool can reach it), its attachments (transcripts, images, files), and its comments. Run cheap verification checks yourself before forming questions.

**Before you form a single question, fan out and gather the assets.** Two questions drive it:
*has this task already been defined?* and *what related material already exists?* Every source
below is cheap, and each has produced a question that should never have been asked — or a whole
definition that had already been written.

The sources are independent, so **run them in parallel** (several tool calls at once; or
spawn one sub-agent per source for a big topic, if your tool supports sub-agents — otherwise do them
yourself, one after another). Don't serialize a sweep that has no dependencies in it.

**A. Has this already been defined?** Run these first — a hit changes the job from *define* to
*update and confirm*.

```bash
# Prior definition, write-up, or notes anywhere in the project or your notes/docs folder (if you keep one)
grep -rl "<ticket-id>\|<ticket-number>" . <your-notes-folder> 2>/dev/null | head
git worktree list | grep -i '<ticket-number>\|<slug-keyword>'   # an existing worktree may already hold a task definition and notes
```

An earlier unattended run may already have left a draft (banner: *"Unattended draft — not
yet confirmed"*). If so, **read it and work from it** — your job becomes confirming or correcting it
with the user, not re-deriving it. Never quietly write a second definition alongside the first.

**B. What related material already exists?**

| Source | Command | What it yields |
|---|---|---|
| **Your own notes or docs folder** (if you keep one) | `grep -ril '<topic vocabulary>' <your-notes-folder>` — and `ls` any runbooks or per-project folders in it | An existing runbook or project log on this exact topic, often with the evidence already gathered |
| **Team knowledge base** (if there is one) | `grep -ril '<topic vocabulary>' <team-docs-folder>`, or its search | The canonical, team-facing account — the version the team believes. Where it and your own notes disagree, that disagreement is itself a finding |
| **Code repo** | `git branch -a \| grep -i '<ticket-number>\|<slug-keyword>'`; `git log --all --oneline --since='3 months ago' \| grep -i '<slug-keyword>'` | A branch or merged fix already exists — read the diff before defining anything; a merged fix changes what the task *is* (merged ≠ deployed) |
| **Team chat** (if you can read it) | search for the term, then read the channel history and threads around the dates it turned up | The live record: who reported it, what was tried, what the conclusion actually was |
| **Git history** | `git log --all --pretty=format:'%h\|%ad\|%an\|%s' --date=format:'%Y-%m-%d %H:%M'`, filtered by formatted date (`--since`/`--until` silently drop commits) | Exact commits, authors, file counts, timestamps |
| **Your ticket system** (if any) | linked pages, merge/review records, sibling tickets | Checklists, prior phases, related work |

**Search the topic's vocabulary, not the ticket's title.** A ticket called "Record the incident" will
not match a runbook named after the failure itself.

**Say what the sweep found — including the misses.** List the assets you gathered (path per hit) in
Evidence, and state plainly when a source came back empty. A silent sweep is indistinguishable from
no sweep, and "nothing in the team docs" is a fact the next stage needs.

**A summary phrase is a working conclusion, not a verdict.** "Ruled X out", "root cause was Y",
"confirmed" — lifted from a chat update, a status post, or your own earlier summary — must be traced
to the artifact that established it before you repeat it to the user as a finding. The artifact is
routinely narrower than the summary.

> In one real case, the authoritative post-mortem for an incident — over a hundred lines, with the
> queries, the proof and a ruled-out table — existed the entire time and surfaced only after the
> definition was done. In its absence a one-line daily chat update ("ruled the release out as the
> cause, file by file") was reported to the user as a verdict; the post-mortem's actual finding was
> narrower — the trigger pointed at the deploy environment rather than code content, *but unproven* —
> and the user had to correct it. The same session also asked the user for incident impact and volume,
> then answered it from the chat history two tool calls later. Both were one grep and one search away.

### 2. Confidence check

State your understanding of the problem in 2–3 sentences and rate your confidence: **High / Medium / Low**. Confidence changes what gets *marked and asked in the draft*, never whether you draft: Medium/Low means more `(unverified)` labels and a bigger appended-questions section, not a pause.

### 3. Verbal-ask exception (only case that interviews)

If the input is a verbal ask with no written source — no ticket, no chat thread, no doc — there is nothing to draft from, so the source is the user. Ask the frontier in one numbered round, each question with your recommended answer:

```
❓ **Q1** - **<question title>**: <question body, choices if useful>

➡️ <your recommended answer>
```

Every task with a written source skips this step entirely.

### 4. Draft, with questions appended

Draft all four sections **now**, from what the evidence sweep established. Then append the questions a blocking interview would have asked:

```
## ❓ Open Questions for the user
❓ **Q1** - **<question title>**: <question body>
➡️ <your recommended answer — the draft assumes this unless corrected>
```

Rules for the appended questions:

- Facts are your job, never the user's — if a question can be answered from the filesystem or a tool, go answer it (or send a sub-agent, if your tool supports it) instead of asking. Every question that two commands could have answered is debt.
- Always cover **actors & volume** if the input didn't: who runs/consumes/approves this, and how often it happens.
- Always cover **ask & motivation** if the input didn't. A ticket that never says what outcome is wanted gets `**Ask:** unclear` in the TL;DR and a question here.
- Where the draft leans on a recommended-but-unconfirmed answer, mark the spot inline: `(assumes Q1)`.
- If something looks like a symptom rather than the root cause, note it as a question — don't diagnose it at this stage.

Present the draft. The user's read IS the gut check — they can correct it, answer the questions, or wave it through to research untouched. Never block waiting for answers; hand off with: **"Next: research-codebase, using the Open Questions as inputs."** (Bug tasks: research's repro recipe then feeds a reproduction attempt before planning.)

### 5. Seed the project notes card

Create or refresh a short `PROJECT_NOTES.md` at the project root — task link, 2-3 sentence description (distilled from Reported Issue), branch, and stage ("task definition drafted, next: research"). This card answers "where's the link to this task?" for the rest of the work; if the task link isn't in context yet, ask for it in its own short message.

## End-to-end mode

Use this mode when the user wants the task taken from start to finish with no further questions
after intake ("just build it", "take this all the way"). The interview happens here, once, **before**
research; after it the run asks the user for nothing but access it lacks and the decisions that
always stay theirs (merging, deploying, spending money, touching production data, deleting things,
sending anything to another person).

- **§ 1 sweep as normal** — cheap checks first; a question two commands could answer is never asked.
- **Verbal ask** (no written source): § 3's one numbered round, which must end with two closers:
  `❓ Qn - **Verifiable outcome**` (your recommended check: the command, the target, the PASS lines)
  and `❓ Qn+1 - **Decisions you're delegating**` (➡️ "implementation approach, file layout, names,
  visual design; merge, deploy, money and anything sent to other people stay yours"). **Brand-new
  project** (nothing exists yet): the project name and kind questions join the same round, before the
  two closers, each with your recommendation — always for a verbal ask (no outcome is stated yet); for
  a written source only when they cannot be derived from it (a stated hostname gives the name, a
  stated runtime gives the kind).
- **User journey (new product or new path).** A brand-new project, or a `**User path:** yes` whose
  screen the sweep found no route for → draft the user journey before the round: who arrives, from
  where, each screen they see and what they do, the end state they see, and the off-path cases (first
  visit, bad input, coming back). The drafted journey joins the round as `❓ Qn - **User journey**`,
  before the two closers — never a round of its own. A written source or specified verbal ask that
  would get **no round** still gets a one-question round for the journey, unless the source already
  states one (normalised, no question). The answered journey goes in the definition as
  `## User journey`, directly under the TL;DR; the User path line becomes its one-sentence summary,
  and the outcome's `**PASS when:**` carries the journey's end state. A change to a screen that exists
  is not a new path — the User path sentence stays enough.
- **Specified verbal ask** — the ask itself names its deliverables (what changes, where) and its
  evidence, so a round would only ask what it already says → treat it as a **written source**
  (next bullet): no round; the outcome is derived from the deliverables and normalised, `## Decisions
  delegated` gets the default ("default — the ask did not restrict it"), and the definition says
  `Intake: specified verbal ask — no round`. Only an ask with no stated deliverable, or one whose
  outcome cannot be derived, gets the round above.
- **Written source** (a file or a ticket): no frontier round. Draft, then validate the outcome: it
  must have all three template lines, and `**Check:**` must be a command that can actually run and
  exits 0 on PASS. A source that states an outcome is normalised into the three template lines
  (`**Check:**`, `**Runs against:**`, `**PASS when:**`) — never asked. A source with no outcome, or
  one that still fails validation after normalising → one round with the outcome question only.
  `## Decisions delegated` absent from the source → write the default: everything except the
  decisions that always stay the user's, marked "default — the source file did not restrict it".
- **§ 4's appended questions are not asked in this mode.** What the sweep could not settle (actors,
  volume, an unstated motivation) goes under `## Open Questions → Research` as input for research,
  never to the user; the only questions they see are this round's.
- A **second round** only when an answer opens a real fork. Never a `## ❓ … deferred` block in this
  mode: answered questions are recorded as `## Open questions — answered at intake` (❓/➡️ with the
  user's answer).
- Output: `task-definition.md` in the working directory (or `tasks/<name>/`). No `PROJECT_NOTES.md`
  step is needed when the run keeps its own progress notes.

## Unattended mode

The default flow already never blocks, so unattended mode (a scheduled or batch run with nobody
watching — the invocation says so explicitly) changes only the two human touchpoints:

- **Step 4 (present)**: nobody is reading, so the appended section is titled
  `## ❓ Questions for the user (deferred — answer at pickup)` and the draft is stamped
  under the TL;DR: `> **Unattended draft <date> — confidence <High/Medium/Low>, not yet
  confirmed by the user.**` A High-confidence draft with zero deferred questions is still
  a draft until the user has read it. The cheap-checks rule bites *harder* here, not
  softer — every question the filesystem could have answered is pure debt in the digest.
- **Step 5 (notes card)**: stage line reads "definition drafted unattended, next: confirm
  at pickup, then research". Never ask for the task link; it came with the task's source.
- **Step 3 (verbal-ask exception)** can't occur — unattended tasks always have a written
  source.

The one hard rule survives unchanged: no silent assumptions — anything you'd have asked
about is either checked, marked `(unverified — see deferred Q3)`, or deferred, never
papered over.
