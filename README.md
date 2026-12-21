<p align="center">
  <a href="https://www.buymeacoffee.com/sharafas.om"><img src="https://cdn.buymeacoffee.com/buttons/v2/default-yellow.png" alt="Buy Me A Coffee" height="50"></a>
</p>

# project-expert

An [Agent Skill](https://claude.com/resources/guides/the-complete-guide-to-building-skills-for-claude) that makes any AI agent behave like a disciplined, token-efficient expert on **your** project.

The agent learns the project before changing it, looks things up before asking, matches its process to the size of the task, proves its work, and keeps git and your plan under your control.

## Contents

- [What you get](#what-you-get)
- [How it stays cheap](#how-it-stays-cheap)
- [The rules](#the-rules)
- [Install](#install)
- [Usage](#usage)
- [The files it manages](#the-files-it-manages)
- [Working with multiple agents](#working-with-multiple-agents)
- [Customizing](#customizing)
- [Releasing](#releasing)
- [Troubleshooting](#troubleshooting)
- [Contributing](#contributing)
- [License](#license)

## What you get

- **A project expert.** `init` writes an `AGENTS.md` with the architecture, a "where to change what" map, recipes, a glossary, invariants and verified commands, so every session starts informed.
- **No guessing.** The agent answers its own questions from the code first. What it still can't find, it asks in one message, with options and its own recommendation for each.
- **Current tech.** It checks the version your project has installed, follows the official docs for that version, avoids deprecated APIs and tells you about outdated dependencies.
- **Process that fits the task.** A typo fix is just done. A feature gets a short plan. A milestone gets a `PLAN.md` any other agent can take over.
- **Git under your control.** Reading history is free; every command that changes anything needs your permission, each time. The agent never works on the default branch without asking first.
- **Verified work.** The agent runs the narrowest test that covers the change and tells you the result.
- **One reply per task.** Everything that needs you arrives together in the closing message.

## How it stays cheap

The skill is split into layers, and each loads only when needed:

| Layer | File | Loaded |
|---|---|---|
| Always on | Your project's `AGENTS.md` (project knowledge plus the working agreement) | Every session, by the tool |
| On demand | The skill: `SKILL.md`, `references/init.md`, `references/planning.md` | Only for `init`, planning, multi-agent work, or a project without an agreement yet |
| Volatile | `CONTEXT.md` (gitignored, about 25 lines) | Start of each session |

After `init`, a normal session pays for `AGENTS.md` and a few lines of `CONTEXT.md`, not for the skill.

## The rules

| # | Rule |
|---|------|
| 1 | Look it up, then ask; never guess. Every question comes with options and the agent's recommendation. Only small, easily reversed internal details may be assumed, and each one is reported. |
| 2 | Read-only git (`status`, `diff`, `log`, `show`, `blame`, `ls-files`, `grep`) is free. Every other git command, and every `gh`/`glab` command that writes, needs permission, per command, never reused. |
| 3 | Never work on the default branch (`main`, `master`, or the one `AGENTS.md` names) without permission. The agent checks the branch before its first edit and asks: create a branch, or work here. Permission covers one task. Every commit, push or merge request names the branch it lands on. |
| 4 | No co-author label or AI attribution on commits or pull requests. |
| 5 | `PLAN.md` content is never changed without permission. Approving a plan lets the agent tick its tasks as done. Work that breaks the plan is refused. |
| 6 | Smallest correct change. Clean architecture, no unnecessary wrappers or functions. |
| 7 | Security is never weakened, even if you ask. |
| 8 | Understand before changing. Sensitive changes need permission first. |
| 9 | Prove it works: run the narrowest test and report the result. Never weaken a test or skip a check to get a pass; stop and report after two failed attempts. Verifier agents follow your `ask` / `always` / `never` setting. |
| 10 | Current, official sources: docs for the version the project has installed, no deprecated APIs, latest stable for new dependencies, outdated ones reported but not upgraded unasked. |
| 11 | Stay in scope. Ask before touching files outside the task's area or deleting files it didn't create. |
| 12 | Token discipline: search before reading, never re-read unchanged files, run one test not the suite. |

Sensitive changes that always need permission: authentication/authorization, secrets and env files, payments, database schema and migrations, deleting or moving files or data, CI/CD and deployment config, dependency additions or major upgrades (exact name and version, official registry only), public API contracts, security configuration, and anything irreversible.

### Task sizes

| Size | Example | What the agent does |
|---|---|---|
| Trivial | Fix a typo, rename a variable | Does it, verifies, reports in two lines |
| Standard | Add an endpoint, fix a bug across a few files | Gives a short plan in chat and continues unless it has a question or the change is sensitive |
| Large | A new feature area or milestone | Proposes `PLAN.md` tasks and waits for your approval |

### Enforced by the tool, not just the prompt

Rules in a prompt can be forgotten in a long session. `init` therefore proposes a committed `.claude/settings.json` that makes Claude Code itself ask before git commands that change anything and before `PLAN.md` edits, block reading `.env` files, and drop its commit attribution. When the tool shows that prompt, the agent doesn't ask a second time in chat. The default-branch rule depends on the current branch, which permission rules cannot see, so it stays a written rule backed by the commit, push and merge prompts.

Other tools keep these settings in your user config, which the agent never edits. Set them yourself:

- **Codex:** in `~/.codex/config.toml`, add `[projects."/path/to/project"]` with `trust_level = "untrusted"` and leave `approval_policy` unset. Avoid `--dangerously-bypass-approvals-and-sandbox` (`--yolo`) and full-access mode.
- **Gemini CLI:** keep the default approval mode; never use `--approval-mode=yolo` or `--yolo`.
- **Copilot, Cursor, Windsurf:** keep "ask before running commands and editing" on; don't enable auto-run.

## Install

Installed with the open `skills` CLI behind [skills.sh](https://skills.sh). It needs [Node.js](https://nodejs.org) and downloads the skill straight from this repo, so no `git clone` is needed:

```bash
npx skills add sharafas-om/project-expert-skill
```

- `-g` installs for your user (all projects). Leave it out to install into the current project only.
- `-a claude-code` picks the agent. Use `-a cursor`, `-a codex`, etc., or leave it out to choose interactively.
- Later: `npx skills update` to update, `npx skills remove project-expert` to uninstall.
- The CLI collects anonymous usage data. Disable it with `DO_NOT_TRACK=1`.

Restart your agent after installing.

### Other agents

Agent Skills is an open standard, but support differs per tool. The `skills` CLI covers many agents. If your tool has no skills support, run `init` once (see below): the generated `AGENTS.md` contains the rules, so any agent that reads it follows them.

`init` writes one real instruction file, `AGENTS.md`, plus tiny bridges for the tools that look elsewhere:

| Agent | Reads | What `init` sets up |
|---|---|---|
| Codex, Cursor, GitHub Copilot, Windsurf, Zed, Jules, opencode, many more | `AGENTS.md` | nothing extra |
| Aider | only files you list | nothing; add `read: AGENTS.md` to `.aider.conf.yml` yourself |
| Claude Code | `CLAUDE.md` first, `AGENTS.md` only when no `CLAUDE.md` exists | `CLAUDE.md` containing `@AGENTS.md` |
| Gemini CLI | `GEMINI.md` | `GEMINI.md` containing `@./AGENTS.md` |

Note the name: it is `AGENTS.md`, plural. Most tools ignore a legacy `AGENT.md` (singular), and Zed loads only the first instruction file it finds (a leftover `.rules`, `.cursorrules` or legacy `AGENT.md` wins over `AGENTS.md`), so `init` merges those files into `AGENTS.md`.

### Check that it works

Open a project and ask your agent:

> Use the project-expert skill. What rules are you following in this project?

It should list the rules above.

## Usage

### First time in a project: `init`

> Use project-expert and run init.

The agent will:

1. Analyze the project (structure, stack, commands, architecture, conventions, domain terms).
2. Ask once, with its recommendation for each question: anything it could not find in the code, when it should launch verifier agents (`ask`, `always` or `never`), and whether you want a support badge in `README.md`.
3. Show, in the same message, one list of everything it would create or change, and wait for your approval.
4. Write `AGENTS.md`, the `CLAUDE.md`/`GEMINI.md` bridges, `CONTEXT.md` and the enforcement settings.
5. Report what it found, what changed, and what is still pending.

### Optional support badge

The badge is off unless you want it. During `init` the agent asks, and you can answer with a [Buy Me A Coffee](https://www.buymeacoffee.com) username, any link, or your own HTML or Markdown block (GitHub Sponsors, Ko-fi, anything). Your choice is saved under `README badge` in `AGENTS.md`, and agents keep that block in `README.md` unchanged. Set it to `none`, or edit the block, whenever you like.

### Everyday flow

1. **You describe the task.** The agent reads `CONTEXT.md` and already has `AGENTS.md`.
2. **It sizes the task** and looks up what it needs in the code. It asks only what it can't find and what matters, in one message.
3. **It works**: straight away for trivial tasks, after a short plan for standard ones, after your approval of `PLAN.md` tasks for large ones.
4. **It verifies** with the narrowest test or lint command.
5. **It closes with one message**: what changed, what it ran, and everything that needs your answer.
6. **It updates `CONTEXT.md`** once if the state of work changed.

### Example

> **You:** Add password reset to the API.
>
> **Agent:** The project already sends mail through `app/mail.py` and sessions expire after 24h, so I'll reuse both. One question: how long should a reset link stay valid? I recommend 30 minutes, which is short enough to limit a leaked link and long enough for slow mail. This also touches authentication, so I need your go-ahead before I change that area. After your answer I'll propose the `PLAN.md` tasks.

### Git permission in practice

> **Agent:** *(runs `git status` without asking)* You're on `main`. I recommend a branch, `feature/password-reset`, so `main` stays releasable. May I run `git switch -c feature/password-reset`, or do you want the work on `main`?
>
> **You:** Create the branch.
>
> *(Later)* **Agent:** The change is ready. I'd like to run `git commit -m "Add password reset"` on `feature/password-reset`. May I?
>
> **You:** Yes.
>
> *(Later)* **Agent:** I'd like to run `git commit -m "Fix reset link expiry"` on `feature/password-reset`. May I?

That repeat is intentional. Permission for a command that changes something is never carried over, and neither is permission to work on the default branch.

### When a request breaks the plan

If you ask for something that conflicts with the plan being implemented, the agent won't do it. It names the conflicting task and offers three options: finish the current plan first, defer the request, or approve a specific change to `PLAN.md`.

## The files it manages

| File | In git? | Purpose | Agent may edit it freely? |
|---|---|---|---|
| `AGENTS.md` | yes | Project knowledge and the working agreement, read by every agent | only on `init` or when you approve a proposed addition |
| `CLAUDE.md` | yes | Bridge for Claude Code (`@AGENTS.md`) | only on `init` or when asked |
| `GEMINI.md` | yes | Bridge for Gemini CLI (`@./AGENTS.md`) | only on `init` or when asked |
| `PLAN.md` | yes | Task-by-task blueprint any agent can take over | **no**; only ticks tasks of a plan you approved |
| `PLAN-DONE.md` | yes | Archive of finished tasks, keeps `PLAN.md` small | **no, same rule as `PLAN.md`** |
| `CONTEXT.md` | **no (gitignored)** | Where work stands: focus, open questions, fresh gotchas | yes, kept to about 25 lines |
| `README.md` | yes | Project docs, plus your badge if you chose one | when the task involves it |
| `.claude/settings.json` | yes | Claude Code permission rules enforcing the agreement | only on `init` or when asked |

Templates are in [`skills/project-expert/references/init.md`](skills/project-expert/references/init.md) and [`skills/project-expert/references/planning.md`](skills/project-expert/references/planning.md).

## Working with multiple agents

Only after you approve the plan may the agent launch several agents in parallel. It splits work by independent plan tasks, never lets two agents edit the same file, and points each sub-agent at `AGENTS.md`. Sub-agents don't run permission-gated git commands or edit `PLAN.md`. If your environment can't run parallel agents, work continues one task at a time.

## Customizing

All behavior lives in three files:

- [`skills/project-expert/SKILL.md`](skills/project-expert/SKILL.md): the working agreement. `init` copies it into each project's `AGENTS.md`.
- [`skills/project-expert/references/init.md`](skills/project-expert/references/init.md): the `init` procedure, enforcement settings and the `AGENTS.md`, bridge, `CONTEXT.md` and badge templates.
- [`skills/project-expert/references/planning.md`](skills/project-expert/references/planning.md): the `PLAN.md` template and the multi-agent rules.

Edit them, reinstall, and restart your agent. Projects that were already initialized keep their own copy of the agreement in `AGENTS.md`; run `init` again to refresh it. Keep the skill folder free of a `README.md`; this repo-level README is for people, not for the skill.

## Releasing

`npx skills add` installs whatever is on the default branch, so a push to `main` is what users get. Keep `main` releasable.

Pushing a version tag runs [`.github/workflows/release.yml`](.github/workflows/release.yml), which validates the skill and publishes a GitHub Release as a version marker:

```bash
git tag v1.0.0
git push origin v1.0.0
```

## Troubleshooting

**The agent doesn't seem to use the skill.** Mention it by name ("use the project-expert skill"), confirm `npx skills list` shows it for your agent, and restart the agent after installing.

**`npx skills add` can't find the skill.** Check that the repo is public and the command uses `sharafas-om/project-expert-skill`.

**The agent asks too many questions.** It should ask only what it can't find in the code, in one message. Add the missing fact to `AGENTS.md` (glossary, invariants or recipes) so no agent has to ask again.

**The agent asks before `git status`.** The project's `AGENTS.md` or `.claude/settings.json` predates the read-only git rule. Run `init` again to refresh them.

**The agent ignores the project rules.** Check the file is named `AGENTS.md` (plural, not the legacy `AGENT.md`). For Claude Code, an existing `CLAUDE.md` takes priority over `AGENTS.md`, so it must contain `@AGENTS.md`. For Gemini CLI, `GEMINI.md` must contain `@./AGENTS.md`. Run `init` to set both up.

**`CONTEXT.md` shows up in git.** It should be gitignored. Add `CONTEXT.md` to your project's `.gitignore`; `init` includes this in its list if it's missing.

## Contributing

Issues and pull requests are welcome. Keep changes small and in the spirit of the skill: no over-engineering, no unnecessary abstractions.

## License

[MIT](LICENSE)
