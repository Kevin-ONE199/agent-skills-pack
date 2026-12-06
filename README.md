# Agent Skills Pack

Three Claude Code skills for disciplined agent work: **evidence before claims**,
**tiered memory** and **clean session handoffs**.

They came out of running a long-lived agent across hundreds of sessions: the failures
that matter are rarely "the model cannot write the code" — they are the agent claiming
success without proof, remembering the wrong thing forever, and losing the thread
between sessions. These skills are the countermeasures.

## What's inside

| Skill | What it enforces |
|---|---|
| [`evidence-first`](evidence-first/SKILL.md) | A falsifiable check + pasted output before "done"; observation vs. inference kept apart |
| [`memory-tiers`](memory-tiers/SKILL.md) | Permanent / stage / ephemeral memory, decided by "will this still be true in three months?" |
| [`window-handoff`](window-handoff/SKILL.md) | Read the previous transcript + scratchpad, extract decisions/evidence/open items, verify live state, close the old window |

`window-handoff` ships with `handoff-scan.ps1`, a streaming transcript filter that keeps
user messages and decision-bearing assistant sentences — a 2.7 MB transcript becomes a
few KB, so a new session can pick up context cheaply.

## Install

Claude Code discovers skills in `~/.claude/skills/<name>/SKILL.md`
(or `<project>/.claude/skills/` for a single repo).

```powershell
# Windows
Copy-Item .\evidence-first, .\memory-tiers, .\window-handoff  $HOME\.claude\skills\ -Recurse
```

```bash
# macOS / Linux (skills are plain text; only handoff-scan.ps1 is PowerShell)
cp -r evidence-first memory-tiers window-handoff ~/.claude/skills/
```

Restart the session (or open a new one) so the skill list reloads.

> **Warning**: if you already have skills with the same names (`evidence-first`,
> `memory-tiers`, `window-handoff`), back them up first — copying this pack replaces them.

## Customize

- `memory-tiers` assumes a `memory/` directory with an index file — rename the paths to
  match your setup.
- `window-handoff` assumes a WAL file (`memory/_wal.md`) and a session directory under
  `~/.claude/projects/`. Adjust the paths and close-window step to your platform.
- `handoff-scan.ps1` takes `-Path`, `-OutFile`, `-Topic`, `-TailHours`. Without `-Path`
  it picks the newest transcript under `~/.claude/projects/`.

## Design notes

- **Skills, not hooks.** These are instructions the agent reads when triggered, so they
  work in any project without installing dependencies.
- **Short over clever.** A skill that is not read is worthless; each one is a few KB.
- **Evidence over vibes.** The templates force a concrete output, not a confidence level.

## License

MIT — see [LICENSE](LICENSE).
