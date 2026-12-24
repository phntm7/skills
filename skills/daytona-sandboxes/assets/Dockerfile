# Agent workspace: Node, common CLI tools, Claude Code, Codex, Playwright + Chromium.
FROM node:24-bookworm
RUN apt-get update \
 && apt-get install -y --no-install-recommends git jq rsync tmux ripgrep ca-certificates \
 && rm -rf /var/lib/apt/lists/*
# Browsers go to a shared path, linked into each home: E2B does not carry ENV into sandboxes.
RUN npm install -g pnpm playwright @anthropic-ai/claude-code @openai/codex \
 && PLAYWRIGHT_BROWSERS_PATH=/opt/ms-playwright playwright install --with-deps chromium \
 && chmod -R a+rX /opt/ms-playwright \
 && for h in /root /home/user /home/node; do \
      mkdir -p "$h/.cache" && ln -s /opt/ms-playwright "$h/.cache/ms-playwright" && chmod 777 "$h/.cache"; \
    done
