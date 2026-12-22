# Planning and agents

Read this before writing or changing `PLAN.md`, and before launching any agent.

## PLAN.md

`PLAN.md` is in git. Every task that is not trivial is planned here before any code is written (rule 5).

The plan must let any agent, from a small model to the most capable one, pick up a task without guessing or asking. Each task is self-contained, small and ordered by dependency. Leave out anything a task does not need: every session that works on the plan reads it. Never write a secret into it.

```markdown
# PLAN

**Goal:** <what this work delivers>
**Status:** <draft, awaiting approval | approved <date>>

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
- **Security:** <the checklist lines that apply and how the task meets them, or "none">
- **Done when:** <observable check, ideally a command and its expected result>
```

### Life of a plan

1. **Draft.** Write the plan with status `draft, awaiting approval`. You may do this without asking, also on the default branch (rule 3). If `PLAN.md` already holds an approved plan with open tasks, do not write into it; see "Plan conflicts" in the agreement.
2. **Ask.** Stop. In one message, give a short summary of the tasks, your open questions with recommendations, and the branch question if you are on the default branch. Write no code yet.
3. **Approved.** Set the status to `approved <date>`. From here, any change to the plan's content needs permission, shown as the exact edit.
4. **Work one task at a time.** Finish it, run its "Done when" check, then ask the agent question (below). Tick the task `[x]` when your check and every check the user approved have passed. Update `CONTEXT.md`.
5. **Clear.** When every task is ticked, replace the whole file with the two lines below and say so in the closing message. Git history keeps the finished plan.

```markdown
# PLAN

No active plan.
```

If the user rejects a draft, change it as they say or clear it.

## Agents

No agent starts without the user's permission for that launch (rule 13). Permission covers that launch only.

### Verifier, then testers

After each plan task is finished and your own check passes, ask in one message whether to launch a verifier agent and, after it, tester agents. Launch only what the user approves, in this order:

1. **Verifier (one agent, read-only).** Brief it with the task ID, the changed files and the "Done when" check. It reviews the change against the task's goal, the agreement and the security checklist, and reports problems. It edits nothing.
2. **Testers.** Brief each with the task ID, the files it may add tests to, and the single test command to run. They add and run tests that cover the change, including the failure and abuse cases the security checklist points to, and report the results. They do not change the code under test.

Report the findings to the user, fix them, and run the approved checks again if the fix was more than trivial. Tick the task only when they pass.

### Several workers in parallel

Propose this only for an approved plan, and only when tasks are independent enough that running them together saves real time. Ask before launching.

- Split by plan task. Two agents never edit the same file.
- Brief each agent with its task ID, the files it owns and its "Done when" check. Tell it to follow `AGENTS.md` rather than pasting the rules into the brief.
- If the environment cannot run parallel agents, work through the tasks in order and say so.

### Every launched agent

- Follows `AGENTS.md`.
- Runs no permission-gated git or hosting command and no sensitive command.
- Launches no agents of its own.
- Does not edit `PLAN.md` or `CONTEXT.md`. It reports back; you tick tasks, update the handover note and ask the user.
