#!/usr/bin/env bash
set -euo pipefail

HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
WORKDIR="$(realpath "${1:-$PWD}")"
[ $# -gt 0 ] && shift

PLUGINS="$HERE/claude-skills/plugins"
SETTINGS="$HERE/claude-container-settings.json"
# Optional: a read-only GitHub token for Claude, stored outside the mounted folder
: "${GH_TOKEN:=$(cat ~/.config/claude-container/gh-token 2>/dev/null)}"
token_env=()
[ -n "$GH_TOKEN" ] && { export GH_TOKEN; token_env=(-e GH_TOKEN); }

[ -d "$WORKDIR" ]            || { echo "Missing workdir: $WORKDIR" >&2; exit 1; }
case "$WORKDIR" in
  / | "$(cd ~ && pwd -P)") echo "Refusing to start in $WORKDIR: Claude would see all of it. Start in a project folder." >&2; exit 1 ;;
esac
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
  "$@")"

exec docker run -it --rm \
  --cap-drop=ALL \
  --security-opt no-new-privileges \
  -v "$WORKDIR":/work \
  -v claude-config:/home/node/.claude \
  -v "$PLUGINS":/opt/plugins:ro \
  -v "$SETTINGS":/opt/settings.json:ro \
  ${token_env[@]+"${token_env[@]}"} \
  -e PROMPT_COMMAND="unset PROMPT_COMMAND; $CLAUDE_CMD" \
  --entrypoint bash \
  claude-code \
  --norc -i
