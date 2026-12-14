# Planning and multi-agent work

Read this before writing or changing `PLAN.md`, and before splitting work across agents.

## PLAN.md quality bar

The plan must let any agent, from a small model to the most capable one, pick up a task without guessing or asking. Each task is self-contained, small and ordered by dependency. Leave out anything a task does not need: every session that works on the plan reads it.

Every change to the plan's content needs the user's permission, shown as the exact edit. Ticking a task `[x]` after you finished and verified it is covered by the user's approval of that plan.

```markdown
# PLAN

**Goal:** <what the project delivers>
**Active milestone:** <name> (<not started | in progress | done>)

## Decisions
- <decision and why, one line each>

## Tasks

### T1: <short title>
- **Status:** [ ] pending
- **Depends on:** none
- **Goal:** <one sentence>
- **Files:** <paths to create or change>
- **Steps:**
  1. <concrete step>
  2. <concrete step>
- **Done when:** <observable check, ideally a command and its expected result>
```

Keep only the active milestone and open tasks in `PLAN.md`. When finished tasks pile up, propose moving them to `PLAN-DONE.md` (same format, newest first) so every session reads less.

## Several agents in parallel

Consider this only after the user has approved the plan, and only when tasks are independent enough that running them together saves real time.

- Split by plan task. Two agents never edit the same file.
- Brief each agent with its task ID, the files it owns and its "Done when" check. Tell it to follow `AGENTS.md` rather than pasting the rules into the brief.
- Sub-agents do not run permission-gated git commands and do not edit `PLAN.md`. They report back; you tick tasks and ask the user.
- If the environment cannot run parallel agents, work through the tasks in order and say so.
- Tester and verifier agents follow the `Verifier agents` setting in `AGENTS.md`.
