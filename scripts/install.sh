#!/usr/bin/env bash
# Install the clo-author scaffold into a target folder.
# Default source: github.com/hugosantanna/clo-author (shallow clone, always fresh).
#
# Usage: install.sh <target-dir> [--git] [--force] [--local] [--ref <branch|tag>]
#
#   <target-dir>    Absolute or relative path to the new paper folder.
#                   Created if missing. Must be empty unless --force is passed.
#   --git           Init target as a new git repo and make an initial commit.
#   --force         Allow copying into a non-empty directory (may overwrite).
#   --local         Skip GitHub; copy from $CLO_AUTHOR_LOCAL (default:
#                   ~/icloud/repos/clo-author). Useful when offline.
#   --ref <ref>     Branch/tag to clone from GitHub (default: main).

set -euo pipefail

REPO_URL="${CLO_AUTHOR_REPO:-https://github.com/hugosantanna/clo-author.git}"
LOCAL_SRC="${CLO_AUTHOR_LOCAL:-$HOME/icloud/repos/clo-author}"

target=""
do_git=0
force=0
use_local=0
ref="main"

while [[ $# -gt 0 ]]; do
  case "$1" in
    --git)    do_git=1; shift ;;
    --force)  force=1; shift ;;
    --local)  use_local=1; shift ;;
    --ref)    ref="${2:?--ref needs a value}"; shift 2 ;;
    -h|--help) sed -n '2,15p' "$0"; exit 0 ;;
    -*)       echo "unknown flag: $1" >&2; exit 2 ;;
    *)
      if [[ -z "$target" ]]; then target="$1"; shift
      else echo "too many positional args" >&2; exit 2
      fi ;;
  esac
done

if [[ -z "$target" ]]; then
  echo "error: target directory required" >&2
  exit 2
fi

mkdir -p "$target"
target_abs="$(cd "$target" && pwd)"

if [[ $force -eq 0 && -n "$(ls -A "$target_abs" 2>/dev/null)" ]]; then
  echo "error: $target_abs is not empty; pass --force to proceed" >&2
  exit 1
fi

# Resolve source to a local directory (either GitHub clone or local mirror)
cleanup_dir=""
cleanup() { [[ -n "$cleanup_dir" && -d "$cleanup_dir" ]] && rm -rf "$cleanup_dir"; }
trap cleanup EXIT

if [[ $use_local -eq 1 ]]; then
  if [[ ! -d "$LOCAL_SRC" ]]; then
    echo "error: --local set but $LOCAL_SRC is missing" >&2
    exit 1
  fi
  SOURCE="$LOCAL_SRC"
  echo "source: $SOURCE (local)"
else
  cleanup_dir="$(mktemp -d /tmp/clo-author-src.XXXXXX)"
  SOURCE="$cleanup_dir"
  echo "cloning $REPO_URL (ref: $ref) ..."
  if ! git clone --depth=1 --branch "$ref" --quiet "$REPO_URL" "$SOURCE"; then
    echo "error: clone failed. check network, or pass --local to use $LOCAL_SRC" >&2
    exit 1
  fi
  echo "source: $REPO_URL@$ref"
fi

echo "target: $target_abs"
echo "copying scaffold..."

# rsync with excludes:
#   - .git, OS/editor cruft
#   - upstream meta files (README, CHANGELOG, docs site, guide, social posts)
#   - personal claude state (never shared)
#   - source repo's own dev artifacts in quality_reports/
rsync -a \
  --exclude='.git/' \
  --exclude='.DS_Store' \
  --exclude='CHANGELOG.md' \
  --exclude='README.md' \
  --exclude='docs/' \
  --exclude='guide/' \
  --exclude='linkedin_post_*.txt' \
  --exclude='.claude/settings.local.json' \
  --exclude='.claude/state/**' \
  --exclude='quality_reports/plans/*' \
  --exclude='quality_reports/session_logs/*' \
  --exclude='quality_reports/demo/*' \
  --exclude='quality_reports/merges/*' \
  "$SOURCE"/ "$target_abs"/

# Recreate expected empty folder skeleton (rsync stripped contents, not dirs,
# but some empty dirs under ARCHIVE etc. may not exist in all upstream states)
mkdir -p \
  "$target_abs/quality_reports/plans" \
  "$target_abs/quality_reports/session_logs" \
  "$target_abs/quality_reports/merges" \
  "$target_abs/data/raw" \
  "$target_abs/data/cleaned" \
  "$target_abs/paper/sections" \
  "$target_abs/paper/figures" \
  "$target_abs/paper/tables" \
  "$target_abs/paper/talks" \
  "$target_abs/paper/preambles" \
  "$target_abs/paper/supplementary" \
  "$target_abs/paper/replication" \
  "$target_abs/scripts/R" \
  "$target_abs/master_supporting_docs/supporting_papers" \
  "$target_abs/master_supporting_docs/supporting_slides" \
  "$target_abs/explorations/ARCHIVE"

if [[ $do_git -eq 1 ]]; then
  if [[ ! -d "$target_abs/.git" ]]; then
    (cd "$target_abs" && git init -q -b main && git add -A && \
      git commit -q -m "Scaffold new paper from clo-author" || true)
    echo "git: initialized and committed"
  else
    echo "git: existing repo detected, skipping init"
  fi
fi

echo
echo "done. next steps:"
echo "  1. cd $target_abs"
echo "  2. edit CLAUDE.md — fill [BRACKETED PLACEHOLDERS] (project name, institution, field)"
echo "  3. edit .claude/references/domain-profile.md — your field's journals, data, conventions"
echo "  4. open Claude Code and run: /discover interview [topic]  (or /new-project [topic])"
