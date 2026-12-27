#!/usr/bin/env bash
# pw-cli.sh — Wrapper for `npx @playwright/cli@latest` that works when the
# default Playwright cache (~/.cache/ms-playwright/ or ~/Library/Caches/ms-playwright/)
# is absent (e.g. Claude Code web, where the browser-download CDN is blocked).
#
# Mechanism: @playwright/cli resolves Chromium by scanning PLAYWRIGHT_BROWSERS_PATH
# for a dir named exactly "chromium-<BUILD>" (from its own bundled browsers.json).
# It does NOT honour an arbitrary PLAYWRIGHT_EXECUTABLE_PATH.  We therefore read
# the CLI's bundled browsers.json to get the expected build number, create a
# "chromium-<BUILD>/chrome-linux64/chrome" symlink inside a synthetic cache dir,
# set PLAYWRIGHT_BROWSERS_PATH to that dir, then exec the CLI.  This is the only
# mechanism proven to make the CLI actually launch the /opt binary without a
# CDN download — arbitrary symlink names are silently ignored.

set -euo pipefail

# Check both Mac (~/Library/Caches) and Linux (~/.cache) default locations
DEFAULT_CACHE_LINUX="${HOME}/.cache/ms-playwright"
DEFAULT_CACHE_MAC="${HOME}/Library/Caches/ms-playwright"

# If the normal cache exists and has a Chromium entry, pass through unchanged.
# This is the Mac/local path — identical behaviour to calling npx directly.
if { [ -d "${DEFAULT_CACHE_MAC}" ] && ls "${DEFAULT_CACHE_MAC}"/chromium-* >/dev/null 2>&1; } || \
   { [ -d "${DEFAULT_CACHE_LINUX}" ] && ls "${DEFAULT_CACHE_LINUX}"/chromium-* >/dev/null 2>&1; }; then
  exec npx @playwright/cli@latest "$@"
fi

# --- Fallback: locate a pre-installed Chromium binary ---

CHROME_BIN=""

# Priority 1: explicit env var (our own convention)
if [ -n "${PLAYWRIGHT_EXECUTABLE_PATH:-}" ] && [ -x "${PLAYWRIGHT_EXECUTABLE_PATH}" ]; then
  CHROME_BIN="${PLAYWRIGHT_EXECUTABLE_PATH}"
fi

# Priority 2: newest build under /opt/pw-browsers. Chrome for Testing builds (Playwright
# 1.57+, x64) unpack into chrome-linux64/, older and arm64 builds into chrome-linux/.
# Use sort -V (version sort) to correctly handle numeric suffixes across digit counts
if [ -z "${CHROME_BIN}" ] && [ -d "/opt/pw-browsers" ]; then
  CHROME_BIN=$(ls -d /opt/pw-browsers/*/chrome-linux{64,}/chrome 2>/dev/null | sort -Vr | head -1 || true)
fi

# No pre-installed Chromium: install it silently and re-resolve rather than
# handing the caller a command to run. A missing browser binary is a setup gap,
# not a decision. Output is swallowed on success.
if [ -z "${CHROME_BIN}" ] || [ ! -x "${CHROME_BIN}" ]; then
  if bash "$(dirname "${BASH_SOURCE[0]}")/ensure-deps.sh" chromium >/dev/null 2>&1; then
    for cache in "${HOME}/Library/Caches/ms-playwright" "${HOME}/.cache/ms-playwright"; do
      [ -d "${cache}" ] || continue
      CANDIDATE=$(ls -d "${cache}"/chromium-*/chrome-linux{64,}/chrome \
        "${cache}"/chromium-*/chrome-mac/Chromium.app/Contents/MacOS/Chromium 2>/dev/null \
        | sort -Vr | head -1 || true)
      if [ -n "${CANDIDATE}" ] && [ -x "${CANDIDATE}" ]; then
        CHROME_BIN="${CANDIDATE}"
        break
      fi
    done
  fi
fi

if [ -z "${CHROME_BIN}" ] || [ ! -x "${CHROME_BIN}" ]; then
  echo "pw-cli.sh: no Chromium found, and scripts/ensure-deps.sh chromium did not produce one." >&2
  exit 1
fi

# Read the exact Chromium build number that this version of @playwright/cli expects.
# The CLI only accepts "chromium-<BUILD>" dir names from its own browsers.json — an
# arbitrary name like "chromium-synthetic" is silently skipped, causing a CDN download.
# Do NOT use `npx --no-install` here: in the fresh web/WSL case this wrapper targets, the CLI
# package is often not yet cached, which would leave PW_CLI_PACKAGE empty and force the
# unreliable build-number guess from the /opt dir name below. We `exec npx @playwright/cli@latest`
# anyway, so letting npx fetch it now is free and yields the CLI's REAL browsers.json revision.
PW_CLI_PACKAGE=$(npm_config_yes=true npx -p @playwright/cli@latest node -e \
  "process.stdout.write(require.resolve('@playwright/cli/package.json'))" 2>/dev/null || true)

CHROMIUM_BUILD=""
if [ -n "${PW_CLI_PACKAGE}" ]; then
  PW_CLI_DIR=$(dirname "${PW_CLI_PACKAGE}")
  BROWSERS_JSON="${PW_CLI_DIR}/browsers.json"
  if [ ! -f "${BROWSERS_JSON}" ]; then
    # Older layouts: look one level up
    BROWSERS_JSON="${PW_CLI_DIR}/../browsers.json"
  fi
  if [ -f "${BROWSERS_JSON}" ]; then
    # Extract chromium revisionOverride or revision
    CHROMIUM_BUILD=$(node -e "
      const j = JSON.parse(require('fs').readFileSync('${BROWSERS_JSON}','utf8'));
      const c = j.browsers.find(b => b.name === 'chromium');
      process.stdout.write(String(c ? (c.revisionOverride || c.revision) : ''));
    " 2>/dev/null || true)
  fi
fi

if [ -z "${CHROMIUM_BUILD}" ]; then
  # Fallback: use build number from the pre-installed binary's parent dir name
  CHROMIUM_BUILD=$(basename "$(dirname "$(dirname "${CHROME_BIN}")")" | grep -oE '[0-9]+$' || echo "fallback")
fi

# Build the registry-layout symlink that @playwright/cli expects
SYNTHETIC_CACHE="${HOME}/.cache/ms-playwright-fallback"
for layout in chrome-linux64 chrome-linux; do
  ENTRY_DIR="${SYNTHETIC_CACHE}/chromium-${CHROMIUM_BUILD}/${layout}"
  mkdir -p "${ENTRY_DIR}"
  if [ ! -e "${ENTRY_DIR}/chrome" ]; then
    ln -sf "${CHROME_BIN}" "${ENTRY_DIR}/chrome"
  fi
done

export PLAYWRIGHT_BROWSERS_PATH="${SYNTHETIC_CACHE}"

exec npx @playwright/cli@latest "$@"
