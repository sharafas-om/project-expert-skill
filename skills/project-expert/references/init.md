# init

Read this when the user says `init` (or `/init`), or asks to set up or refresh the agent files. The goal is a project any agent can work in as an expert from its first message.

Contents: [Procedure](#procedure) · [AGENTS.md](#agentsmd) · [Bridges](#claudemd-and-geminimd-bridges) · [CONTEXT.md](#contextmd) · [README badge](#readme-badge-optional) · [Enforcement settings](#enforcement-settings)

## Procedure

1. **Analyze.** Structure, stack, entry points, run/build/test/lint commands (including how to run a single test), layers and dependency direction, conventions, domain terms, existing docs, CI, env handling. Also the security picture: where untrusted input enters, how authentication and authorization are done and where the checks live, where secrets are kept and loaded, which data is sensitive, and the known pitfalls of this stack. Never open secret files to learn this; read the code that loads them. Use read-only git (`log`, `blame`) where history explains a design. Search and sample; do not read every file. Run the test and lint commands once if the tool lets you, so `AGENTS.md` records verified commands and not guesses.
2. **Check what exists:** `AGENTS.md`, the `CLAUDE.md` and `GEMINI.md` bridges, `PLAN.md`, `CONTEXT.md`, `README.md`, `.claude/settings.json`, and a `.gitignore` entry for `CONTEXT.md`.
   - **Legacy `AGENT.md` (singular):** most agents ignore it, and the few that read it (Amp, Zed, Windsurf) can pick it instead of `AGENTS.md`. Include renaming it to `AGENTS.md` (or merging, if both exist) in your list.
   - **Other instruction files** (`.rules`, `.cursorrules`, `.cursor/rules/`, `.github/copilot-instructions.md`, `.windsurfrules`, `.clinerules`, a `CLAUDE.md` or `GEMINI.md` with real content): include merging their content into `AGENTS.md` and turning them into bridges. Never drop useful content. Zed loads only the first of these files it finds, so one left behind hides `AGENTS.md` there.
3. **Ask once, in one message.** Give each question its options and the one you recommend, with the reason:
   - The questions your analysis could not answer and that change what you write.
   - **Default branch:** if `git status` shows you are on it, ask whether to create a branch for the init changes (recommended) or write them here (rule 3).
   - **README badge:** "Do you want a support badge (for example Buy Me A Coffee) in `README.md`?" It is optional and off by default. If yes, take their username or link, or a complete HTML/Markdown block of their own (see [README badge](#readme-badge-optional)).
   - The list of everything you will create, change, rename or merge, including the enforcement settings below. Wait for approval of the list; that approval covers the listed items, so do not ask again per file. `init` never touches an existing `PLAN.md`.
4. **Write `AGENTS.md`** from the template. Fill the project sections from your analysis, record the settings, and copy the whole "Working agreement" section of `SKILL.md` verbatim so agents without this skill follow the same rules. If an existing `AGENTS.md` has an agreement with a lower or missing `Agreement version`, or a "Strict rules" section from a previous version of this skill, replace that section with the current agreement. Leftovers of earlier versions go on your list too: the `Verifier agents` setting in `AGENTS.md` (agents now always ask), and the `Edit(/PLAN.md)` and `Edit(/PLAN-DONE.md)` lines in `.claude/settings.json`. Leave an existing `PLAN-DONE.md` alone and mention that it is no longer used.
5. **Add the bridges**, the enforcement settings, and the badge if the user chose one.
6. **Create or refresh `CONTEXT.md`** and make sure `.gitignore` lists it.
7. **Report briefly:** what you found, what you wrote, what is pending. Tell the user which user-level settings to check for their other tools (see [Enforcement settings](#enforcement-settings)).

## AGENTS.md

One instruction file for every agent, at the repository root, named `AGENTS.md` (plural, uppercase). Every session pays for it, so write facts an agent cannot see quickly from the code, one line each, and leave out any section that would be empty. Aim for under about 200 lines including the agreement.

````markdown
# AGENTS.md

## Project
- **What it is:** <one or two lines>
- **Stack:** <languages, frameworks, key libraries with major versions>

## Commands (verified <date>)
- run: `<cmd>` · build: `<cmd>` · lint: `<cmd>`
- test all: `<cmd>` · test one file or case: `<cmd>`

## Architecture
- <layer>: `<path>` (<what it owns>)
- Dependency direction: <e.g. routes -> services -> repositories>
- Forbidden: <e.g. UI code importing from the data layer>

## Where to change what
- <concern, e.g. HTTP routes>: `<path>`
- <concern, e.g. database access>: `<path>` (only place allowed to <...>)

## Recipes
- To add <a common thing, e.g. an endpoint>: copy `<existing example path>`, then <the two or three places to register it>.

## Glossary
- **<domain term>:** <what it means here>

## Invariants
- <something that must stay true, e.g. "every query filters by tenant_id">

## Security
- **Untrusted input enters at:** <e.g. HTTP handlers in `<path>`, webhook `<path>`, file uploads>
- **Authentication / authorization:** <mechanism, and the one place the checks live>
- **Secrets:** <where they are kept and how code reads them; never in the repo>
- **Sensitive data:** <e.g. personal data in `<table>`; never logged>
- **Stack pitfalls:** <the traps of this framework and how the project avoids them>

## Gotchas
- <a lasting trap and how to avoid it>

## Done means
- <e.g. lint passes, the tests covering the change pass, no new warnings>

## Settings
- **Default branch:** <e.g. main; agents never work on it without permission>
- **README badge:** <none, or the exact block to keep in README.md>

## Files agents use
- `PLAN.md` (in git): the plan every non-trivial task starts with. Approved by the user, ticked task by task, cleared when all tasks are done.
- `CONTEXT.md` (gitignored): the handover note. Read first, keep short.
- `CLAUDE.md` / `GEMINI.md`: one-line bridges that import this file. All instructions live here.

## Working agreement
<copy the whole "Working agreement" section of SKILL.md here, verbatim, with its subsections>
````

## CLAUDE.md and GEMINI.md bridges

Claude Code loads `AGENTS.md` by itself only in recent versions and only when no `CLAUDE.md` exists; Gemini CLI reads `GEMINI.md`. The bridges make both load `AGENTS.md` in every case, so there is one source of truth. Each contains only the import line.

`CLAUDE.md`:

```markdown
@AGENTS.md
```

`GEMINI.md`:

```markdown
@./AGENTS.md
```

Tool-specific extras may stay in a bridge below the import line.

Aider does not load `AGENTS.md` by itself. If the user works with Aider, tell them to add `read: AGENTS.md` to `.aider.conf.yml`.

## CONTEXT.md

Gitignored and volatile: the handover note that lets another agent continue the work. Only what the next session needs and cannot get from `AGENTS.md`, `PLAN.md` or the code. Do not repeat the project summary, map or commands here. Keep it under about 25 lines, and never put a secret in it.

```markdown
# CONTEXT (not in git)

_Updated: <date> by <agent/model>_

## Focus
- Branch: <name>; uncommitted changes: <none | which files>
- Working on: <PLAN.md task ID or one line>
- Done: <what is finished>
- Next step: <the exact next action>
- Last check: `<command>` -> <result>

## Open questions
- <awaiting the user's answer>

## Fresh gotchas
- <found recently; propose moving lasting ones to AGENTS.md>
```

## README badge (optional)

Add a badge only if the user said yes, and use only what they gave you. Never invent a username or link.

For a Buy Me A Coffee username, build this block and put it at the top of `README.md`:

```html
<p align="center">
  <a href="https://www.buymeacoffee.com/<username>"><img src="https://cdn.buymeacoffee.com/buttons/v2/default-yellow.png" alt="Buy Me A Coffee" height="50"></a>
</p>
```

If the user gave another link (GitHub Sponsors, Ko-fi, Patreon) or their own block, use that instead, and ask where it should go if they did not say. Record the final block under `README badge` in `AGENTS.md`. From then on, keep it in `README.md` unchanged whenever the README is edited. If the setting is `none`, add nothing and leave any existing badge alone.

## Enforcement settings

Text rules can be forgotten in a long session; the tool's permission rules cannot. Include these in the init list.

**Claude Code: `.claude/settings.json`** (committed, so every clone gets it). Rules are checked in the order deny, ask, allow, and the first match wins.

```json
{
  "$schema": "https://json.schemastore.org/claude-code-settings.json",
  "attribution": { "commit": "", "pr": "" },
  "permissions": {
    "allow": [
      "Bash(git status *)",
      "Bash(git diff *)",
      "Bash(git log *)",
      "Bash(git show *)",
      "Bash(git blame *)",
      "Bash(git ls-files *)",
      "Bash(git grep *)"
    ],
    "ask": [
      "Bash(git add *)",
      "Bash(git commit *)",
      "Bash(git push *)",
      "Bash(git pull *)",
      "Bash(git fetch *)",
      "Bash(git merge *)",
      "Bash(git rebase *)",
      "Bash(git reset *)",
      "Bash(git restore *)",
      "Bash(git checkout *)",
      "Bash(git switch *)",
      "Bash(git branch *)",
      "Bash(git stash *)",
      "Bash(git tag *)",
      "Bash(git clean *)",
      "Bash(git rm *)",
      "Bash(git mv *)",
      "Bash(git cherry-pick *)",
      "Bash(git revert *)",
      "Bash(git config *)",
      "Bash(git remote *)",
      "Bash(git apply *)",
      "Bash(git am *)",
      "Bash(git worktree *)",
      "Bash(git submodule *)",
      "Bash(git update-ref *)",
      "Bash(git gc *)",
      "Bash(git init *)",
      "Bash(git clone *)",
      "Bash(git bisect *)",
      "Bash(git notes *)",
      "Bash(git replace *)",
      "Bash(git filter-branch *)",
      "Bash(git reflog *)",
      "Bash(git prune *)",
      "Bash(git update-index *)",
      "Bash(git symbolic-ref *)",
      "Bash(git -C *)",
      "Bash(git -c *)",
      "Bash(git * --output*)",
      "Bash(gh pr create *)",
      "Bash(gh pr edit *)",
      "Bash(gh pr merge *)",
      "Bash(gh pr close *)",
      "Bash(gh pr comment *)",
      "Bash(gh pr review *)",
      "Bash(gh pr ready *)",
      "Bash(gh pr reopen *)",
      "Bash(gh issue create *)",
      "Bash(gh issue edit *)",
      "Bash(gh issue close *)",
      "Bash(gh issue reopen *)",
      "Bash(gh issue comment *)",
      "Bash(gh issue delete *)",
      "Bash(gh release *)",
      "Bash(gh repo *)",
      "Bash(gh workflow run *)",
      "Bash(gh workflow enable *)",
      "Bash(gh workflow disable *)",
      "Bash(gh run rerun *)",
      "Bash(gh run cancel *)",
      "Bash(gh secret *)",
      "Bash(gh variable *)",
      "Bash(gh api *)",
      "Bash(glab mr create *)",
      "Bash(glab mr update *)",
      "Bash(glab mr merge *)",
      "Bash(glab mr close *)",
      "Bash(glab mr reopen *)",
      "Bash(glab mr approve *)",
      "Bash(glab mr note *)",
      "Bash(glab issue create *)",
      "Bash(glab issue update *)",
      "Bash(glab issue close *)",
      "Bash(glab issue reopen *)",
      "Bash(glab issue note *)",
      "Bash(glab issue delete *)",
      "Bash(glab release *)",
      "Bash(glab repo *)",
      "Bash(glab ci run *)",
      "Bash(glab ci retry *)",
      "Bash(glab ci cancel *)",
      "Bash(glab variable *)",
      "Bash(glab api *)"
    ],
    "deny": [
      "Read(.env)",
      "Read(.env.*)",
      "Read(*.pem)",
      "Read(*.key)",
      "Read(*.p12)",
      "Read(*.pfx)",
      "Read(id_rsa*)",
      "Read(id_ed25519*)"
    ]
  }
}
```

- **Windows:** the PowerShell tool has its own rules. Add a `PowerShell(...)` copy of every `Bash(git ...)`, `Bash(gh ...)` and `Bash(glab ...)` line.
- The default-branch rule (rule 3) depends on the current branch, which permission rules cannot see, so it stays a written rule. The `ask` prompts on `git commit`, `git push` and `git merge` are its backstop.
- `attribution` with empty strings removes Claude Code's commit trailer and pull request footer (rule 4). On Claude Code 2.1.281 or later, `"attribution": false` does the same; the form above also works on older versions.
- A trailing ` *` also matches the bare command, and each part of a compound command is checked separately. An `ask` rule wins over an `allow` rule, so `git diff --output=<file>` prompts even though `git diff` is allowed.
- A rule matches only the form it names: `Bash(git push *)` does not match `git -C <dir> push`. The `git -C` and `git -c` entries catch those two forms; for any other unusual form the written rule still applies: ask in chat. Permission rules reduce mistakes; they are not a security boundary.
- `PLAN.md` is not under `ask`: the agent drafts it, ticks tasks and clears it many times, and the user's approval in chat is the gate (rule 5).
- The deny patterns match at any depth under the folder Claude Code was started in. `.env.*` also covers `.env.example`, and `*.key` or `*.pem` can match a file that is not a secret (a public certificate, test fixtures). If the project needs agents to read such a file, narrow the pattern with the user.
- The deny rules cover the file tools and common shell readers (`cat`, `head`, `tail`), not every script. Do not rely on them as the only protection for secrets.
- If the file already exists, merge these entries in and keep every existing rule. Add project-specific entries (other secret files, deploy commands) only after asking.

**Other tools** keep approval settings in user-level config outside the project. Never edit those; tell the user:

- **Codex:** in `~/.codex/config.toml`, add `[projects."<absolute project path>"]` with `trust_level = "untrusted"`, and leave `approval_policy` unset (setting it overrides the project's trust level). Do not use `--dangerously-bypass-approvals-and-sandbox` (alias `--yolo`), the older `--full-auto`, `danger-full-access` or `approval_policy = "never"`.
- **Gemini CLI:** keep the default approval mode; never start it with `--approval-mode=yolo` or `--yolo`.
- **GitHub Copilot, Cursor, Windsurf and others:** keep agent mode on "ask before running commands and editing"; do not enable auto-run or auto-approve.
