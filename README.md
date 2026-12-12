<p align="center">
  <a href="https://www.buymeacoffee.com/sharafas.om"><img src="https://cdn.buymeacoffee.com/buttons/v2/default-yellow.png" alt="Buy Me A Coffee" height="50"></a>
</p>

# project-expert

An [Agent Skill](https://claude.com/resources/guides/the-complete-guide-to-building-skills-for-claude) that makes any AI agent behave like a disciplined expert on **your** project, and forces it to follow a strict set of working rules.

The agent asks instead of assuming, never touches git without permission, plans in a `PLAN.md` any other agent can take over, and keeps a gitignored `CONTEXT.md` so new sessions start fast and cheap.

## Contents

- [What you get](#what-you-get)
- [The strict rules](#the-strict-rules)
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

- **No guessing.** Doubts are asked and confirmed before any work starts.
- **Git under your control.** Every git command needs your permission, one command at a time, every time.
- **A real blueprint.** `PLAN.md` is task-by-task, with acceptance criteria, so any agent from small to frontier can pick up where another stopped.
- **Cheap, fast sessions.** `CONTEXT.md` carries context between sessions and models.
- **One-command onboarding.** `init` analyzes a project and sets up or updates every required file.
- **Clean code.** Clean architecture, no unnecessary wrappers or abstractions, security always.

## The strict rules

| # | Rule |
|---|------|
| 1 | Analyze the prompt first. Ask about any doubt and wait for confirmation. Never assume. |
| 2 | No git command without permission. Permission is per command and is never reused, even for the same command. |
| 3 | Commits never include a co-author label. |
| 4 | `PLAN.md` is never touched without explicit permission. Tasks that break the current plan are refused. |
| 5 | Clean architecture. No over-engineering, no unnecessary wrappers or functions. |
| 6 | Security is never compromised, even if you ask the agent to bypass it. |
| 7 | Understand before changing. Sensitive changes need permission first. |
| 8 | Tester/verifier agents are launched only after asking you. |
| 9 | Research uses the latest official and trusted documentation only. |
| 10 | Every `README.md` must contain the Buy Me A Coffee block (see the top of this file). |
| 11 | The agent lists the files it will change before editing. Anything else, and any delete or overwrite of a file it didn't create, needs permission. |
| 12 | Token discipline: search before reading, never re-read unchanged files, keep `CONTEXT.md` and `PLAN.md` small. |

Sensitive changes that always need permission: authentication/authorization, secrets and env files, payments, database schema and migrations, deleting or moving files or data, CI/CD and deployment config, dependency additions or major upgrades (exact name and version, official registry only), public API contracts, security configuration, and anything irreversible.

### Enforced by the tool, not just the prompt

Rules in a prompt can be forgotten in a long session. `init` therefore proposes a committed `.claude/settings.json` that makes Claude Code itself ask before every git command and every `PLAN.md` edit, and block reading `.env` files. When the tool shows that prompt, the agent doesn't ask a second time in chat, which saves a round trip.

Other tools keep these settings in your user config, which the agent never edits. Set them yourself:

- **Codex:** in `~/.codex/config.toml`, add `[projects."/path/to/project"]` with `trust_level = "untrusted"`. Avoid `--full-auto` and full-access mode.
- **Gemini CLI:** keep the default approval mode; never use `--yolo`.
- **Copilot, Cursor, Windsurf:** keep "ask before running commands and editing" on; don't enable auto-run.

## Install

No `git clone` needed. Pick one option, then restart your agent.

### Option 1: `skills` CLI (Claude Code, Cursor, Codex and many more)

Requires [Node.js](https://nodejs.org). This is the open `skills` CLI behind [skills.sh](https://skills.sh); it downloads the skill straight from this repo.

```bash
npx skills add sharafas-om/project-expert-skill
```

- `-g` installs for your user (all projects). Leave it out to install into the current project only.
- `-a claude-code` picks the agent. Use `-a cursor`, `-a codex`, etc., or leave it out to choose interactively.
- Later: `npx skills update` to update, `npx skills remove project-expert` to uninstall.
- The CLI collects anonymous usage data. Disable it with `DO_NOT_TRACK=1`.

### Option 2: one-line script (Claude Code, no Node needed)

**macOS / Linux**

```bash
curl -fsSL https://raw.githubusercontent.com/sharafas-om/project-expert-skill/main/install.sh | bash
```

**Windows (PowerShell)**

```powershell
irm https://raw.githubusercontent.com/sharafas-om/project-expert-skill/main/install.ps1 | iex
```

The script downloads the latest release and installs it to `~/.claude/skills/project-expert` (on Windows, `%USERPROFILE%\.claude\skills\project-expert`), replacing any older copy. It needs `curl` plus `unzip` or `python3` on macOS/Linux; PowerShell has everything it needs built in.

Piping a script into a shell runs code from the internet. If you prefer to read it first, open [`install.sh`](install.sh) or [`install.ps1`](install.ps1), or use Option 1 or 4.

Environment variables: `CLAUDE_SKILLS_DIR` changes the skills folder, and `SKILL_URL` points at a different package (for example your fork).

### Option 3: Claude.ai and Claude desktop app

1. Download `project-expert.skill` from the [latest release](https://github.com/sharafas-om/project-expert-skill/releases/latest).
2. Open **Settings > Capabilities > Skills**, click **Upload skill**, and select the file.
3. Turn the skill on.

Menu names can change between app versions. If you can't find it, check Anthropic's current skills documentation.

### Option 4: manual

Copy the whole `skills/project-expert/` folder (not just `SKILL.md`) into your agent's skills directory, for example:

```bash
cp -R skills/project-expert ~/.claude/skills/
```

| Agent | Personal skills folder | Project skills folder |
|---|---|---|
| Claude Code | `~/.claude/skills/` | `.claude/skills/` |
| OpenAI Codex | `~/.agents/skills/` | `.agents/skills/` |
| GitHub Copilot | `~/.copilot/skills/` | `.github/skills/` (also reads `.claude/skills/` and `.agents/skills/`) |

For other agents, check their skills documentation. The one-line scripts accept the same folders, e.g. `CLAUDE_SKILLS_DIR=~/.agents/skills` for Codex.

Remove it later by deleting that folder.

### Other agents

Agent Skills is an open standard, but support differs per tool. Option 1 covers many agents. If your tool has no skills support, run `init` once (see below): the generated `AGENTS.md` contains the rules, so any agent that reads it follows them.

`init` writes one real instruction file, `AGENTS.md`, plus tiny bridges for the tools that look elsewhere:

| Agent | Reads | What `init` sets up |
|---|---|---|
| Codex, Cursor, GitHub Copilot, Windsurf, Zed, Aider, Jules, opencode, many more | `AGENTS.md` | nothing extra |
| Claude Code | `CLAUDE.md` first, `AGENTS.md` only when no `CLAUDE.md` exists | `CLAUDE.md` containing `@AGENTS.md` |
| Gemini CLI | `GEMINI.md` | `GEMINI.md` containing `@./AGENTS.md` |

Note the name: it is `AGENTS.md`, plural. A legacy `AGENT.md` (singular) is not read by these tools.

### Check that it works

Open a project and ask your agent:

> Use the project-expert skill. What rules are you following in this project?

It should list the strict rules above.

## Usage

### First time in a project: `init`

> Use project-expert and run init.

The agent will:

1. Analyze the project (structure, stack, commands, architecture, conventions).
2. Update `AGENTS.md`, the `CLAUDE.md`/`GEMINI.md` bridges, `CONTEXT.md` and `README.md` if they exist, or list them as missing tasks if they don't. A legacy `AGENT.md` is offered for renaming to `AGENTS.md`.
3. Ask your permission before creating anything missing, and before any change to `PLAN.md`.
4. Report what it found, what changed, and what is still pending.

### Everyday flow

1. **You describe the task.** The agent reads `CONTEXT.md`, `AGENTS.md` and `PLAN.md` first.
2. **It asks about every doubt** in one message and waits.
3. **It proposes plan tasks** and asks permission to write them to `PLAN.md`.
4. **You approve.** It lists the files it will change, then builds task by task, staying in scope.
5. **It reports**, and asks permission to mark the finished task complete in `PLAN.md`.
6. **It asks whether to launch a tester/verifier agent.** Nothing runs until you answer.
7. **It updates `CONTEXT.md`** once for the next session, keeping it under about 60 lines.

### Example

> **You:** Add password reset to the API.
>
> **Agent:** Before I start: should reset links expire, and after how long? Which email provider does the project use? Also, this touches authentication, so I need your permission to proceed with changes in that area. Once you answer, I'll propose the tasks for `PLAN.md`.

### Git permission in practice

> **Agent:** I'd like to run `git status`. May I?
>
> **You:** Yes.
>
> *(Later)* **Agent:** I'd like to run `git status` again. May I?

That repeat is intentional. Permission is never carried over.

### When a request breaks the plan

If you ask for something that conflicts with the plan being implemented, the agent won't do it. It names the conflicting task and offers three options: finish the current plan first, defer the request, or approve a specific change to `PLAN.md`.

## The files it manages

| File | In git? | Purpose | Agent may edit it freely? |
|---|---|---|---|
| `AGENTS.md` | yes | The one instruction file every agent reads | only on `init` or when asked |
| `CLAUDE.md` | yes | Bridge for Claude Code (`@AGENTS.md`) | only on `init` or when asked |
| `GEMINI.md` | yes | Bridge for Gemini CLI (`@./AGENTS.md`) | only on `init` or when asked |
| `PLAN.md` | yes | Task-by-task blueprint any agent can take over | **no, permission for every change** |
| `CONTEXT.md` | **no (gitignored)** | Shared memory between sessions and models | yes, kept short and current |
| `README.md` | yes | Project docs, must include the badge block | when the task involves it |
| `PLAN-DONE.md` | yes | Archive of finished tasks, keeps `PLAN.md` small | **no, same rule as `PLAN.md`** |
| `.claude/settings.json` | yes | Claude Code permission rules enforcing the strict rules | only on `init` or when asked |

Templates for all of them are in [`skills/project-expert/references/templates.md`](skills/project-expert/references/templates.md).

## Working with multiple agents

Only after you approve the plan may the agent launch several agents in parallel. It splits work by independent tasks that touch different files, never lets two agents edit the same file, and passes the strict rules (git, `PLAN.md`, security) to each sub-agent. If your environment can't run parallel agents, work simply continues one task at a time.

## Customizing

All behavior lives in two files:

- [`skills/project-expert/SKILL.md`](skills/project-expert/SKILL.md): the rules and workflow.
- [`skills/project-expert/references/templates.md`](skills/project-expert/references/templates.md): templates for `AGENTS.md`, `PLAN.md`, `CONTEXT.md` and the README badge.

Edit them, reinstall, and restart your agent. Keep the skill folder free of a `README.md`; this repo-level README is for people, not for the skill.

## Releasing

Releases are automated by [`.github/workflows/release.yml`](.github/workflows/release.yml). Pushing a version tag validates the skill, builds `project-expert.skill`, and publishes a GitHub Release with it attached:

```bash
git tag v1.0.0
git push origin v1.0.0
```

The one-line installers and the Claude.ai download always use the **latest** release, so publish a release before sharing the install commands.

To build the package by hand instead:

```bash
cd skills && zip -r ../project-expert.skill project-expert
```

## Troubleshooting

**The agent doesn't seem to use the skill.** Mention it by name ("use the project-expert skill"), confirm it is enabled (Claude.ai) or installed in the skills folder (Claude Code), and restart Claude Code after installing.

**The one-line installer fails with 404.** No release has been published yet. Push a version tag (see [Releasing](#releasing)) and try again.

**`npx skills add` can't find the skill.** Check that the repo is public and the command uses `sharafas-om/project-expert-skill`.

**"unzip or python3 is required".** Install one of them, or use Option 1 or 4.

**The agent asks too many questions.** That is the first rule working as intended. Give more detail up front, and it will ask less.

**The agent ignores the project rules.** Check the file is named `AGENTS.md` (plural, not the legacy `AGENT.md`). For Claude Code, an existing `CLAUDE.md` takes priority over `AGENTS.md`, so it must contain `@AGENTS.md`. For Gemini CLI, `GEMINI.md` must contain `@./AGENTS.md`. Run `init` to set both up.

**`CONTEXT.md` shows up in git.** It should be gitignored. Add `CONTEXT.md` to your project's `.gitignore`; `init` lists this as a task if it's missing.

## Contributing

Issues and pull requests are welcome. Keep changes small and in the spirit of the skill: no over-engineering, no unnecessary abstractions.

## License

[MIT](LICENSE)
