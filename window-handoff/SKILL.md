---
name: window-handoff
description: Session handoff protocol. After a new window or a context compaction, read the previous session's transcript and scratchpad, extract decisions/evidence/open items, write them back to memory, and close the old window. Triggers: new window, handoff, continue yesterday, resume context, after compaction.
---

# Window handoff

Goal: **a new window should continue the previous one, not meet the user again.**

Order matters; skipping a step means the handoff is incomplete.

## 1. Take over

1. **Read the scratchpad (WAL)**: the last 2–3 sections of `memory/_wal.md`. It holds the previous window's decisions and drafts.
2. **Find the previous transcript** in the session directory (e.g. `~/.claude/projects/<project>-<hash>/`):
   - Take the newest `.jsonl` files by mtime, **excluding the current session** (its tail contains messages from this turn).
   - **Filter before reading** (the cheapest step):
     ```powershell
     # Keep all user messages + assistant sentences containing decision/evidence/TODO keywords.
     # Skip tool calls, system messages and API records.
     pwsh -NoProfile -File .\handoff-scan.ps1 -Path "<old-session>.jsonl" -OutFile "$env:TEMP\scan-<id>.txt"
     ```
     A 2.7 MB transcript should compress to a few KB. Write such a script once; it is the cheapest way to carry context.
   - Read the filtered file. Only dig into a full section when it genuinely needs the full history.
   - Fallback: stream-parse the JSONL for user text + tails of assistant text blocks.
3. **Extract core nodes** (compress, don't retell):
   - Decisions, corrections, concrete values (PIDs, paths, versions, amounts)
   - Done items **with evidence** (command output, log line, status code)
   - Open items + why they are blocked
   - The user's wording preferences
4. **Write back to `_wal.md`** under a new section `## <date> <time> handoff: <old-session-id>`, one line per node:
   `- [type] content`. Back up memory files before editing.
5. **Verify live state** (memory is a snapshot, not live):
   - Prefer a health-check script over manually listing processes.
   - Only re-check items that failed / look suspicious: process list, log mtimes, ports, proxy exit.
6. **Report a 60-second summary**: where I am, what is running, what is blocked, next step. Conclusion first, plain language.
7. **Close the old window** — handoff is not complete until this is done:
   - Identify the old window process (compare start times with the current one).
   - Close it via UI Automation (`WindowPattern.Close()`) or the platform's window API.
   - Verify: the window is gone and the old process exited.
   - If it cannot be closed, tell the user to click ×. Never leave it silently.

## 2. Three hard standards

- **Evidence**: "still running" needs a PID or log time; "done" needs the source of the output. If there is no evidence, say you don't know.
- **Make gaps explicit**: unanswered questions and unverified inferences from the old window get their own list; they must not be inherited as facts.
- **Consistent vocabulary**: keep the same names and terms the project already uses.

## 3. Automation (optional)

A `SessionStart` hook can inject the WAL tail into the new session automatically, saving step 1. Steps 2–6 still need to be done.
