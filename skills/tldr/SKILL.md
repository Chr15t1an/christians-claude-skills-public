---
name: tldr
description: Turn a wall of text (usually a long agent/technical response) into a plain-English decision brief — what we're doing, where we're at, what needs deciding, and a recommendation. Use when the user says "tldr", "tldr that", "what are you actually saying", "too long", "what do I need to decide", or has just received a long technical response and needs to choose what to do next. NOT for code refactoring (that is the built-in /simplify).
license: MIT
---

# TL;DR — decision brief

The user just got a wall of text and needs to decide what to do next. Your job is NOT to summarize the text — it's to orient them and tee up the decision, in plain English.

## Target
- **No argument** → your own previous response (the wall of text they just got).
- **Pasted text or a file path** → that content, same treatment.

## Output — this exact shape, ~10 lines total

> **What we're doing:** one sentence. The goal, not the mechanism.
> **Where we're at:** one or two sentences. Done / in flight / just found out.
> **What needs deciding:** the open question as a this-or-that. "Do we A, or B?" with one line each on what A and B mean in practice.
> **My call:** which option, and the why in a few words.
> **Blocking:** only if something actually is. Otherwise omit the line.

If there's genuinely nothing to decide, say so in one line — "Nothing to decide — it's running; next checkpoint is X" — and stop. Never invent a decision or stakes to fill the shape.

**If a cheap check would settle the question, that IS the call — don't guess ahead of it.** When the decision turns on a fact you could establish in a query, a file read, or a single command, write **My call: one query first — `<the check>`** instead of picking a side. The shape demands a recommendation, and that pressure will push you to opine on an empirical question you haven't checked; a confident wrong call costs more than the ten seconds of checking, because the user acts on it. (Origin: this skill once recommended investigating a suspected runaway process and escalating it to a teammate — two queries afterward showed the process had already stopped days earlier *and* that most of the cost was legitimate load, reversing both halves of the advice one turn later.) This applies only to facts genuinely within reach right now — a real judgment call between two known options still gets a real call.

## Rules
- **Plain English, minimum technicality.** They may be cold, mid-juggling five other things. Say "the login page breaks on refresh," not "auth.ts:42 null-derefs on hydrate."
- **No unexplained shorthand — ever.** First mention of any acronym, version tag, codename, or identifier: expand it or describe what it is. If they'd have to already know it, they don't.
- **Keep a technical fact only if the decision hinges on it** — and translate it ("the export is 4 million rows," not the index name). Everything else stays in the original text, which is one scroll away.
- **Hard cap ~10 lines / ~120 words.** Over the cap, cut facts — never add sections, never nest bullets.
- This preference overrides any general "dense bullets, keep technical detail" style. That style is for work output; this skill is for a human deciding.

## Example
**User:** "tldr" (after a long dry-run report on a search-index migration)

> **What we're doing:** moving our logs to a newer search system before the old one stops getting updates.
> **Where we're at:** dry run done. Everything passed except one field whose type changes in the new system, which would break tag searches.
> **What needs deciding:** do we fix that field's setup first (safe, adds ~a day), or migrate now and fix tags after (faster, tag search broken for ~4M records meanwhile)?
> **My call:** fix first. A day is cheap; broken search on live data isn't.
