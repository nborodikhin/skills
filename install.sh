#!/usr/bin/env bash
#
# install.sh — symlink the skills in this repo into the skill directories that
# Claude Code, Codex, and opencode read from.
#
# Installs are symlinks pointing back at this repo, so `git pull` here updates
# every installed copy at once. Re-running is safe: existing symlinks are
# refreshed, real directories are left untouched.
#
# Run with no arguments for interactive prompts:
#
#     ./install.sh
#
set -euo pipefail

# Absolute path to this repo (so symlinks are valid regardless of cwd).
REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# ---- discover skills (any subdirectory containing a SKILL.md) ---------------
skills=()
for d in "$REPO_DIR"/*/; do
  [ -f "${d}SKILL.md" ] || continue
  skills+=("$(basename "$d")")
done

if [ "${#skills[@]}" -eq 0 ]; then
  echo "No skills found in $REPO_DIR (looked for */SKILL.md)." >&2
  exit 1
fi

echo "Found ${#skills[@]} skill(s): ${skills[*]}"
echo

# ---- scope: user-level or project-level ------------------------------------
read -rp "Install scope — [u]ser or [p]roject? [u/p] " scope
case "${scope,,}" in
  u|user|"") scope=user ;;
  p|project) scope=project ;;
  *) echo "Unknown scope: $scope" >&2; exit 1 ;;
esac

project_root=""
if [ "$scope" = project ]; then
  read -rp "Project directory [${PWD}]: " project_root
  project_root="${project_root:-$PWD}"
  project_root="$(cd "$project_root" && pwd)"  # normalize / validate
fi

# ---- which tools -----------------------------------------------------------
echo
echo "Which tools? (space-separated: claude codex opencode; default: all)"
read -rp "> " tools_input
tools_input="${tools_input:-claude codex opencode}"
read -ra tools <<< "$tools_input"

# Resolve a tool name to its target skills directory for the chosen scope.
target_dir_for() {
  local tool="$1"
  case "$tool" in
    claude)
      [ "$scope" = user ] && echo "$HOME/.claude/skills" || echo "$project_root/.claude/skills" ;;
    codex)
      [ "$scope" = user ] && echo "$HOME/.codex/skills" || echo "$project_root/.codex/skills" ;;
    opencode)
      [ "$scope" = user ] && echo "$HOME/.config/opencode/skills" || echo "$project_root/.opencode/skills" ;;
    *)
      echo "" ;;
  esac
}

# ---- link ------------------------------------------------------------------
echo
for tool in "${tools[@]}"; do
  dest="$(target_dir_for "$tool")"
  if [ -z "$dest" ]; then
    echo "!! Unknown tool '$tool' — skipping." >&2
    continue
  fi
  echo "== $tool -> $dest"
  mkdir -p "$dest"
  for skill in "${skills[@]}"; do
    link="$dest/$skill"
    src="$REPO_DIR/$skill"
    if [ -e "$link" ] && [ ! -L "$link" ]; then
      echo "   skip  $skill (real directory already exists, not a symlink)"
      continue
    fi
    ln -sfn "$src" "$link"
    echo "   link  $skill"
  done
done

echo
echo "Done."
