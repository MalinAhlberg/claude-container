#!/usr/bin/env bash
set -euo pipefail

HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
WORKDIR="$(realpath "${1:-$PWD}")"
[ $# -gt 0 ] && shift

PLUGINS="$HERE/claude-skills/plugins"
SETTINGS="$HERE/claude-container-settings.json"
# Optional: a read-only GitHub token for Claude, only from this file. A GH_TOKEN
# already set in your shell (for example gh's own) is never passed on.
GH_TOKEN=$(cat ~/.config/claude-container/gh-token 2>/dev/null || true)
token_env=()
[ -n "$GH_TOKEN" ] && { export GH_TOKEN; token_env=(-e GH_TOKEN); }

[ -d "$WORKDIR" ]            || { echo "Missing workdir: $WORKDIR" >&2; exit 1; }
# Refuse a folder that is or holds your home folder, or this repository: Claude
# could read your keys, or change this script, which runs on your computer.
holds() { [ "$1" = / ] || case "$2/" in "$1"/*) true ;; *) false ;; esac; }
for d in "$(cd ~ && pwd -P)" "$(cd "$HERE" && pwd -P)"; do
  holds "$WORKDIR" "$d" && { echo "Refusing to start in $WORKDIR: it is or holds $d. Start in a project folder." >&2; exit 1; }
done

# Git hooks and git settings run on your computer when you use git there, so
# Claude may not change them: mount them read-only. Claude can still commit.
git_ro=()
if [ -d "$WORKDIR/.git" ]; then
  mkdir -p "$WORKDIR/.git/hooks"
  for p in .git/hooks .git/config; do
    [ -e "$WORKDIR/$p" ] && git_ro+=(-v "$WORKDIR/$p:/work/$p:ro")
  done
fi
[ -d "$PLUGINS/nbis" ]       || { echo "Missing: $PLUGINS/nbis" >&2; exit 1; }
[ -d "$PLUGINS/nbis-safety" ]|| { echo "Missing: $PLUGINS/nbis-safety" >&2; exit 1; }
[ -f "$SETTINGS" ]           || { echo "Missing: $SETTINGS" >&2; exit 1; }

# Run claude from an interactive bash, so that Ctrl+Z (suspend) can be
# undone with `fg`. With claude as the only process there is no shell to
# resume it from. PROMPT_COMMAND starts claude once, at bash's first prompt.
CLAUDE_CMD="$(printf '%q ' claude \
  --plugin-dir /opt/plugins/nbis \
  --plugin-dir /opt/plugins/nbis-safety \
  --settings /opt/settings.json \
  --append-system-prompt "Only /work is kept and visible to the user; everything else, /tmp and your scratchpad included, is lost when the container stops. Save every script, result or report the user may want in /work and tell them the path." \
  "$@")"

exec docker run -it --rm \
  --cap-drop=ALL \
  --security-opt no-new-privileges \
  -v "$WORKDIR":/work \
  ${git_ro[@]+"${git_ro[@]}"} \
  -v claude-config:/home/node/.claude \
  -v "$PLUGINS":/opt/plugins:ro \
  -v "$SETTINGS":/opt/settings.json:ro \
  ${token_env[@]+"${token_env[@]}"} \
  -e PROMPT_COMMAND="unset PROMPT_COMMAND; $CLAUDE_CMD" \
  --entrypoint bash \
  claude-code \
  --norc -i
