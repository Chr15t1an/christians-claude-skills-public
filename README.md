# Christian's Claude Skills (public)

A small set of [Agent Skills](https://code.claude.com/docs/en/skills) I use day to day and think are worth sharing. Skills are plain folders with a `SKILL.md` — they work in Claude Code, Cursor, Codex, Copilot, and the other agents the [`skills`](https://github.com/vercel-labs/skills) CLI supports.

This repo is the public subset. The rest of my skills are wired to my own infrastructure and stay private.

## Install

```bash
npx skills add Chr15t1an/christians-claude-skills-public
```

Or install a single skill:

```bash
npx skills add Chr15t1an/christians-claude-skills-public/skills/tldr
```

Or clone and run the included script, which copies every skill into `~/.claude/skills/`:

```bash
git clone https://github.com/Chr15t1an/christians-claude-skills-public.git && cd christians-claude-skills-public && ./install.sh
```

## Skills

### `tldr`

Turns a wall of technical text into a plain-English decision brief: what we're doing, where we're at, what needs deciding, and a recommendation.

It exists because the useful output of a long agent response is almost never a summary — it's *the decision you now have to make*. So the skill enforces a fixed ~10-line shape ending in a call, bans unexplained shorthand, and caps length hard.

The part worth stealing even if you don't install it: when the decision turns on a fact the agent could just go check, the recommendation is **"run this check first"** rather than a guess. Forcing a recommendation out of a model is exactly the pressure that produces confident wrong answers on empirical questions.

Say "tldr" after a long response. Not for code cleanup — that's `/simplify`.

## Safety

Every skill here is instructions only. No scripts, no network calls, no credentials, nothing executed on your machine. Read the `SKILL.md` before installing — that's the whole thing.

## License

MIT — see [LICENSE](LICENSE).
