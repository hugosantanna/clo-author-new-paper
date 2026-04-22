---
name: new-paper
description: >
  Install the clo-author scaffold into a folder to start a new empirical
  economics paper/research project. Clones the latest scaffold from
  github.com/hugosantanna/clo-author and copies the .claude infrastructure,
  CLAUDE.md template, paper/ LaTeX skeleton, data/, scripts/, quality_reports/,
  explorations/, templates/, Bibliography_base.bib, and .gitignore into the
  target folder. Trigger on: "start a new paper", "new paper project",
  "install clo-author", "scaffold a paper", "clone clo-author into X",
  "set up a new research project".
---

# new-paper: Install the clo-author scaffold

Use this skill when the user wants to start a new paper/research project using
the clo-author scaffold. The script clones from
`https://github.com/hugosantanna/clo-author` (default) so the scaffold is
always fresh. A `--local` flag is available for offline use.

## What it does

Runs `scripts/install.sh <target>`, which:

1. Shallow-clones `hugosantanna/clo-author` (branch `main` by default) into a
   temp dir — or uses `~/icloud/repos/clo-author` if `--local` is passed.
2. Rsyncs the scaffold into `<target>`, excluding:
   - `.git/`, `.DS_Store`, editor/OS cruft
   - Upstream meta: `README.md`, `CHANGELOG.md`, `docs/`, `guide/`, social posts
   - Personal Claude state: `.claude/settings.local.json`, `.claude/state/**`
   - Source-repo artifacts: `quality_reports/{plans,session_logs,merges,demo}/*`
     (folders are recreated empty so the workflow still writes into them)
3. Optionally `git init`s the target with an initial commit (`--git`).
4. Prints next-step instructions.

## How to invoke

1. **Get the target path from the user.** If they said "start a new paper on
   minimum wage," ask where it should live (e.g.,
   `~/icloud/repos/min-wage-paper`). Don't guess the path.
2. **Run the script** via Bash:
   ```bash
   ~/.claude/skills/new-paper/scripts/install.sh <target-dir> [--git] [--local] [--ref <branch>]
   ```
   - `--git`: offer this; init + initial commit. Don't assume.
   - `--local`: only when user says they're offline or wants the local mirror.
   - `--ref <branch-or-tag>`: for pinning to a specific clo-author version.
   - `--force`: only if user explicitly says to install into a non-empty dir.
3. **Show the script's output** to the user (the "next steps" block at the
   end is meant for them).
4. **Offer to fill in CLAUDE.md placeholders** (`[YOUR PROJECT NAME]`,
   `[YOUR INSTITUTION]`, `[YOUR FIELD]`) if the user has already mentioned the
   topic/field.

## Arguments the user may give

- Target folder path (required).
- Project topic/name → use to pre-fill `[YOUR PROJECT NAME]` after install.
- Field (economics by default; also finance, accounting, etc.) → pre-fill
  `[YOUR FIELD]`.
- "Also init git" / "make it a repo" → add `--git`.
- "Use local" / "I'm offline" → add `--local`.

## What NOT to do

- Don't symlink — the user will edit CLAUDE.md and other files per-project.
- Don't `cd` inside the script; just print the path.
- Don't push to GitHub or create a remote unless the user asks.
- Don't run `/new-project` or any other clo-author skill from inside this
  one — the user opens Claude Code in the new folder to do that.

## Environment overrides

- `CLO_AUTHOR_REPO`: override clone URL (default
  `https://github.com/hugosantanna/clo-author.git`).
- `CLO_AUTHOR_LOCAL`: override local-mirror path (default
  `~/icloud/repos/clo-author`).

## If the clone fails

Most likely the user is offline or the branch name is wrong. Offer to retry
with `--local` (uses `~/icloud/repos/clo-author`).
