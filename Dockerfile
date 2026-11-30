FROM node:22-slim

RUN apt-get update \
 && apt-get install -y --no-install-recommends \
    git ca-certificates ripgrep curl jq bubblewrap socat python3 python3-matplotlib \
    shellcheck \
 && rm -rf /var/lib/apt/lists/* \
 && npm install -g @anthropic-ai/claude-code

ENV CLAUDE_CONFIG_DIR=/home/node/.claude
RUN mkdir -p "$CLAUDE_CONFIG_DIR" /work \
 && chown node:node "$CLAUDE_CONFIG_DIR" /work

USER node
WORKDIR /work
ENTRYPOINT ["claude"]
