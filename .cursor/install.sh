#!/usr/bin/env bash
# Idempotent Cloud Agent bootstrap for datawarehouse-dbd-mcp.
# Installs the Bun toolchain, project dependencies, and the Playwright
# Chromium browser + system libraries used for the DBD WAF bootstrap.
set -euo pipefail

cd "$(dirname "$0")/.."

# 1. Bun toolchain (not present in the default base image). Install once and
#    expose it on PATH for every shell (login, non-login, terminals, agent).
if ! command -v bun >/dev/null 2>&1; then
  curl -fsSL https://bun.sh/install | bash
fi
export BUN_INSTALL="${BUN_INSTALL:-$HOME/.bun}"
export PATH="$BUN_INSTALL/bin:$PATH"
sudo ln -sf "$BUN_INSTALL/bin/bun" /usr/local/bin/bun
sudo ln -sf "$BUN_INSTALL/bin/bunx" /usr/local/bin/bunx

# 2. Project dependencies (frozen to the committed lockfile). The package.json
#    postinstall hook downloads the Playwright Chromium build automatically.
bun install --frozen-lockfile

# 3. Guarantee Chromium's OS libraries are present. This is a no-op on the
#    default base image but keeps the setup portable if the base changes.
sudo "$BUN_INSTALL/bin/bunx" playwright install-deps chromium

# 4. Type-check so setup fails loudly on a broken checkout.
bun run typecheck
