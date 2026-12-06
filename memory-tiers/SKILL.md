---
name: memory-tiers
description: Three memory tiers (permanent / stage / ephemeral). Before writing any memory, making a decision, or opening/closing a session, judge how long the fact will live. Triggers: memory, remember, write to memory, weight, permanent, stage, ephemeral, archive, expire, cleanup, handoff.
---

# Memory tiers

> It splits facts by **how long they live**, not by how important they sound.

## The three tiers

| Tier | What goes in | Expiry | Where | Frontmatter |
|---|---|---|---|---|
| **Permanent** | Who I am, boundaries, the user's preferences, verified lessons, relationship facts | Never. Only changed when **evidence disproves it**, with a trace | `memory/*.md` + top of the index | `tier: permanent` |
| **Stage** | Active projects, current strategy, open to-dos, unfinished threads | When the stage ends (done / cancelled / replaced) → demote & archive | `memory/*.md` + "active" section of the index | `tier: stage` + `expires:` |
| **Ephemeral** | Only meaningful for this task: temp paths, today's model, today's quota, a PID | Discarded when the task ends; **never enters formal memory** | Scratchpad / WAL only (7 days) or dropped | none |

## The probe (ask in this order)

1. **"Will this still be true in three months?"**
   - Always true → permanent
   - True only for this stage → stage
   - May change tomorrow → ephemeral
2. If still ambiguous: **"Does it change who I am / how I treat the user, or is it a parameter of the current task?"**
   - Former → permanent; latter → stage.

**Ignore tone, length and gravity.** A throwaway sentence can be a permanent rule; a long essay can be an ephemeral parameter.

## Promotion and demotion

- **Promote**: the same fact appears ≥3 times, or the user explicitly calls it a rule → one tier up; write a line "↑ promoted from X, because …".
- **Demote**: stage ends → move to an archive file or delete; a permanent entry proven wrong → **edit it**, writing "❌ old / ✅ new / why", never add a second entry that contradicts the first.
- **The tier is decided by the facts, not by what I want.** Do not defend an outdated conclusion because "I wrote it before".
- An ephemeral fact seen ≥3 times → promote to stage as a candidate, not straight to permanent.

## Routine actions

1. **On session start**: read the scratchpad, sort each item; anything in stage that has expired gets marked/archived.
2. **When the user speaks**: a concrete value / decision / correction / proper noun / preference → **decide the tier first, then write it down**.
3. **Before writing formal memory**: pass the probe; frontmatter must carry `tier:`.
4. **Before closing a session**: write "current state + next action" for stage items; ephemeral items never enter formal memory.
5. **Daily / on cleanup**: run your own memory audit (or just re-read the index) and process:
   - expired → archive or extend
   - >45 days untouched → decide whether the stage is over
   - missing `expires:` on stage files → fix it

## Red lines

- Ephemeral data (temp PIDs, today's quota, this run's filenames) **never** goes to permanent.
- Permanent entries change only by user decision or by evidence + a recorded trace.
- Archiving is not deleting: stage items go to an archive index, corrections keep a backup.
