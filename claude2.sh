#!/usr/bin/env bash
set -euo pipefail

HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
WORKDIR="$(realpath "${1:-$PWD}")"
[ $# -gt 0 ] && shift

PLUGINS="$HERE/claude-skills/plugins"
SETTINGS="$HERE/claude-container-settings.json"

[ -d "$WORKDIR" ]            || { echo "Missing workdir: $WORKDIR" >&2; exit 1; }
[ -d "$PLUGINS/nbis" ]       || { echo "Missing: $PLUGINS/nbis" >&2; exit 1; }
[ -d "$PLUGINS/nbis-safety" ]|| { echo "Missing: $PLUGINS/nbis-safety" >&2; exit 1; }
[ -f "$SETTINGS" ]           || { echo "Missing: $SETTINGS" >&2; exit 1; }

exec docker run -it --rm \
  --cap-drop=ALL \
  --security-opt no-new-privileges \
  -v "$WORKDIR":/work \
  -v claude-config:/home/node/.claude \
  -v "$PLUGINS":/opt/plugins:ro \
  -v "$SETTINGS":/opt/settings.json:ro \
  claude-code \
  --plugin-dir /opt/plugins/nbis \
  --plugin-dir /opt/plugins/nbis-safety \
  --settings /opt/settings.json \
  "$@"
