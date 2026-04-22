# clo-author-new-paper

A [Claude Code](https://docs.anthropic.com/en/docs/claude-code) skill that
scaffolds a new empirical research project from the
[clo-author](https://github.com/hugosantanna/clo-author) template in one
command.

It clones the latest scaffold, strips the upstream meta files you don't need
(README, CHANGELOG, docs site, personal state), and drops you into a clean
paper folder with `.claude/`, `CLAUDE.md`, the LaTeX skeleton, and empty
`quality_reports/` directories ready for the workflow to write into.

---

## Install

Clone this repo as a skill directory inside your Claude Code skills folder:

```bash
git clone https://github.com/hugosantanna/clo-author-new-paper.git \
  ~/.claude/skills/new-paper
```

Claude Code discovers skills in `~/.claude/skills/` on next launch. The skill
will appear as `new-paper` (the folder name, not the repo name).

### Requirements

- `bash`, `rsync`, `git` (all standard on macOS/Linux)
- Network access for the default GitHub clone mode, or a local checkout of
  `clo-author` for `--local` mode.

---

## Usage

### From Claude Code (preferred)

Just say what you want in natural language. Examples that trigger the skill:

- *"Start a new paper on minimum wage at `~/icloud/repos/min-wage-paper`"*
- *"Scaffold a clo-author project in `~/work/new-project`"*
- *"Install clo-author into this folder"*

Claude will run the installer, then offer to fill in the `CLAUDE.md`
placeholders (project name, institution, field) from context.

### From the shell directly

```bash
~/.claude/skills/new-paper/scripts/install.sh <target-dir> [flags]
```

**Flags**

| Flag            | What it does                                                          |
|-----------------|-----------------------------------------------------------------------|
| `--git`         | Initialize target as a new git repo with an initial commit.           |
| `--local`       | Skip GitHub; copy from `$CLO_AUTHOR_LOCAL` (default `~/icloud/repos/clo-author`). |
| `--ref <ref>`   | Branch or tag to clone from GitHub (default `main`).                  |
| `--force`       | Allow installing into a non-empty directory.                          |
| `-h`, `--help`  | Show usage.                                                           |

**Examples**

```bash
# Latest main, init git
~/.claude/skills/new-paper/scripts/install.sh ~/icloud/repos/my-paper --git

# Pin to a release tag
~/.claude/skills/new-paper/scripts/install.sh ~/work/paper --ref v4.2.0

# Offline — copy from local mirror
~/.claude/skills/new-paper/scripts/install.sh ~/work/paper --local
```

---

## What it copies

From the clo-author repo:

- `.claude/` — agents, hooks, references, rules, skills, settings
- `CLAUDE.md` — project configuration template (fill in placeholders)
- `MEMORY.md`, `Bibliography_base.bib`, `.gitignore`, `.github/`
- `paper/` — LaTeX skeleton (sections, figures, tables, talks, preambles, quarto, replication, supplementary, `latexmkrc`)
- `data/`, `scripts/`, `explorations/`, `master_supporting_docs/`, `templates/`
- Empty `quality_reports/{plans,session_logs,merges,demo}/` so the workflow
  has somewhere to write.

## What it excludes

- `.git/`, `.DS_Store`, editor/OS cruft
- Upstream meta files: `README.md`, `CHANGELOG.md`, `docs/`, `guide/`, social posts
- Personal Claude state: `.claude/settings.local.json`, `.claude/state/**`
- Source-repo artifacts: contents of `quality_reports/plans/`,
  `session_logs/`, `merges/`, `demo/` (folders are recreated empty)

---

## Environment overrides

| Variable             | Default                                                    | Purpose                                |
|----------------------|------------------------------------------------------------|----------------------------------------|
| `CLO_AUTHOR_REPO`    | `https://github.com/hugosantanna/clo-author.git`           | Clone URL                              |
| `CLO_AUTHOR_LOCAL`   | `~/icloud/repos/clo-author`                                | Local mirror path (used with `--local`) |

---

## After install

The installer prints these next steps:

1. `cd <target>`
2. Edit `CLAUDE.md` — fill `[BRACKETED PLACEHOLDERS]` (project name, institution, field).
3. Edit `.claude/references/domain-profile.md` — your field's journals, data sources, conventions.
4. Open Claude Code and run `/discover interview [topic]` or `/new-project [topic]`.

---

## License

MIT. See [LICENSE](LICENSE).
