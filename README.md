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

### The task process: `task-definition` → `research-codebase` → `build-plan` → `execute-plan` → `code-review`

Five skills that take a piece of work from "I need this done" to done and checked. Each one writes a file the next one reads, so you can stop after any step and pick up later, or in a new chat.

| Skill | Say | It writes |
|---|---|---|
| `task-definition` | "define this task" | `task-definition.md`: what is being asked, the evidence, the open questions. It never picks a solution. |
| `research-codebase` | "research the codebase" | `research-codebase.md`: how the existing system works today. It documents; it does not prescribe. |
| `build-plan` | "build the plan" | `implementation-plan.md`: a phased plan with a check at the end of each phase. |
| `execute-plan` | "execute the plan" | The change itself, one phase at a time, running each phase's check. |
| `code-review` | "review the implementation" | `code-review.md`: the result judged against the definition, the research and the plan. |

Why split it up: an agent asked to "just do it" skips the two steps that prevent most bad work, which are saying clearly what is being asked and finding out how things work before changing them. Splitting the work also means the part that needs you (the definition) is separate from the parts that don't.

Install all five, or one at a time:

```bash
npx skills add Chr15t1an/christians-claude-skills-public/skills/task-definition
```

### `retro`

Looks back over the session for friction (a wrong assumption, a step repeated, something you had to explain twice) and proposes concrete fixes: a skill update, a note, a short how-to. Nothing is applied until you approve it.

It exists because a long chat forgets. What the agent learned in this session is gone in the next one unless it is written down somewhere the next session reads.

Say "retro" at the end of a session.

## Safety

Every skill here is one markdown file of instructions. None ships a script, makes a network call of its own or asks for credentials. The task-process skills do tell your agent to act in your project (read files, run your tests, make commits), which is their job. Read the `SKILL.md` before installing — that's the whole thing.

## License

MIT — see [LICENSE](LICENSE).
