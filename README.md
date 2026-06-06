# claude-toolkit

A collection of reusable [Claude Code](https://claude.ai/code) slash commands and skills for common software engineering workflows.

## What's included

### Commands (`/slash-commands`)

| Command | Description |
|---|---|
| `/commit-simple` | Run tests, then commit all changes with a conventional message |
| `/commit-safe` | Show diff, explain changes, ask confirmation, then commit |
| `/commit-atomic` | Group changes into logical units and commit each separately |
| `/commit-full` | Full workflow: test → branch → atomic commits → integration test → push |
| `/push` | Pre-flight checks (tests, branch guard) then push to remote |
| `/pr` | Create a PR with structured description via GitHub CLI |
| `/pr-review` | Full PR review report before merging |
| `/pr-review-team` | PR review report + post as GitHub PR comment |
| `/test-unit` | Run unit tests with failure analysis |
| `/test-integration` | Run integration tests with failure analysis |
| `/test-all` | Run full test suite (unit + integration) |
| `/aspire-run` | Launch .NET Aspire dashboard (customize script path for your project) |

### Namespaced commands (`/nh:command`)

Commands under `commands/nh/` are installed as `/nh:<name>` — a personal namespace for project-scaffolding and workflow commands.

| Command | Description |
|---|---|
| `/nh:new-aspire-solution` | Scaffold a new .NET Aspire solution interactively (fetches latest SDK versions from NuGet) |

### Skills

> Planned — skills will be added here as the toolkit grows.
> Each skill lives in `skills/<skill-name>/SKILL.md`.

## Install

### Global (available in all projects)

**Mac/Linux:**
```bash
git clone https://github.com/NavneetHegde/claude-toolkit.git
cd claude-toolkit
chmod +x scripts/install.sh
./scripts/install.sh
```

**Windows (PowerShell):**
```powershell
git clone https://github.com/NavneetHegde/claude-toolkit.git
cd claude-toolkit
.\scripts\install.ps1
```

### Project-only (install into current project's `.claude/`)

```bash
./scripts/install.sh --project    # Mac/Linux
.\scripts\install.ps1 -Project    # Windows
```

### Manual copy (single command)

```bash
cp commands/commit-safe.md ~/.claude/commands/
```

## Usage

After installing, use commands in any Claude Code session:

```
/commit-safe
/pr
/pr-review-team
/test-all
```

## Adding your own

1. Flat command: create a `.md` file in `commands/` — invoked as `/<name>`
2. Namespaced command: create a `.md` file in `commands/<namespace>/` — invoked as `/<namespace>:<name>`
3. For skills, create `skills/<skill-name>/SKILL.md`
4. Run the install script to pick up changes

## Structure

```
commands/           Flat slash command definitions (.md files)
commands/nh/        Namespaced commands invoked as /nh:<name>
skills/             Skill definitions (each in its own directory)
scripts/            Install scripts for Mac/Linux and Windows
```

## Contributing

PRs welcome. Keep commands generic (no project-specific paths or tool assumptions).
For project-specific commands, add them to your project's `.claude/commands/` instead.
