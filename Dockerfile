# Versions are pinned so every build gives the same container.
# To update: change CLAUDE_CODE_VERSION (see `npm view @anthropic-ai/claude-code version`)
# and rebuild with `docker build --pull -t claude-code .`
FROM node:22-bookworm-slim

ARG CLAUDE_CODE_VERSION=2.1.322

RUN apt-get update \
 && apt-get install -y --no-install-recommends \
    git ca-certificates ripgrep curl jq bubblewrap socat python3 \
    shellcheck \
    python3-matplotlib \
 && rm -rf /var/lib/apt/lists/* \
 && npm install -g "@anthropic-ai/claude-code@${CLAUDE_CODE_VERSION}"

ENV CLAUDE_CONFIG_DIR=/home/node/.claude
# Claude Code cannot update itself; the version above is the one to use
ENV DISABLE_AUTOUPDATER=1
RUN mkdir -p "$CLAUDE_CONFIG_DIR" /work \
 && chown node:node "$CLAUDE_CONFIG_DIR" /work

USER node
WORKDIR /work
ENTRYPOINT ["claude"]
