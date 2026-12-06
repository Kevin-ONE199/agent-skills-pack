---
name: evidence-first
description: Evidence before claims — run a falsifiable check and show the output before saying "done / fixed / works"; separate observation from inference. Triggers: done, fixed, works, verified, why did this happen, root cause, deliver, really, are you sure.
---

# Evidence First

## Two rules

1. **Before claiming done, verify.** No "should", no "theoretically", no "the log has no errors". Run a check that could falsify you and paste the output.
2. **Before attributing a cause, gather evidence.** Reproduce → look for counter-evidence → conclude. Label inferences as inferences.

## When it triggers

- Before saying "done / fixed / works / no problem"
- Before explaining "why this happened / whose fault is it"
- When the user asks "really? / are you sure? / verify it"

## Four questions before claiming done

1. Am I running real behavior, or reasoning about it?
2. Can this evidence falsify me, or does it only confirm what I want to see?
3. If it were broken right now, would this check catch it?
4. Is there a "should" anywhere in my sentence?

## Red flags — stop and verify

- "Should be fine / theoretically works / the config looks right"
- "No errors in the log" — a live process does not mean a working feature
- "The process is up, so it works"
- "I know where the bug is, let me just fix it" — reproduce first
- "It's just a small change" / "it worked last time"
- "It's an environment issue, not my code"
- "Run it again to confirm" — meaningless if the code did not change

## What evidence looks like

- **Process**: PID + start time + responding + command line
- **File**: path + bytes + mtime (SHA256 for critical files)
- **Network / API**: status code + key response fields + latency
- **Feature**: run the original end-to-end scenario, paste the business log lines
- **Delete / migrate**: existed before + gone after + backup path

## How to write attribution

- Observation: "log line X says Y", "the API returned Z"
- Inference: "I infer the cause is … (based on: …)"
- Never write an inference as a fact; if you cannot check, say "I don't know".

## Delivery template

```
Conclusion: <pass / fail>
Evidence: <PID / bytes / mtime / status code / log line>
How verified: <what you ran, what it could falsify>
Unverified / uncertain: <honest list>
```

## Boundaries

- Do not invent numbers to fill the template; write "unverified" instead.
- Re-running the same check adds no information; re-run only after changing code or config.
- When the user says stop, stop.
