#!/usr/bin/env bash
# Builds Luna from source on macOS and installs it to /Applications.
#
# Usage:  bash install.sh [--force]
#   --force   overwrite an existing /Applications/Luna.app
#
# Exit codes:
#   0  installed
#   1  error (message printed)
#   2  Luna already installed; rerun with --force to overwrite
set -euo pipefail
trap 'echo "install.sh failed at line $LINENO" >&2' ERR

FORCE=0
if [[ "${1:-}" == "--force" ]]; then
  FORCE=1
fi

if [[ "$(uname)" != "Darwin" ]]; then
  echo "This script is for macOS. On Windows use install.ps1." >&2
  exit 1
fi

if ! xcode-select -p >/dev/null 2>&1; then
  echo "Xcode Command Line Tools are missing. Install them with: xcode-select --install" >&2
  exit 1
fi

if ! command -v swift >/dev/null 2>&1; then
  echo "swift not found. Install Xcode or the Command Line Tools." >&2
  exit 1
fi

cd "$(dirname "$0")"

if [[ -d "/Applications/Luna.app" && "$FORCE" -eq 0 ]]; then
  echo "Luna already installed at /Applications/Luna.app. Rerun with --force to overwrite." >&2
  exit 2
fi

echo "==> Building release binary (swift build -c release)"
swift build -c release

echo "==> Assembling Luna.app"
bash scripts/build_app.sh

echo "==> Installing to /Applications"
rm -rf "/Applications/Luna.app"
ditto "dist/Luna.app" "/Applications/Luna.app"

echo "==> Done. Luna is in /Applications. Open it from there so Start at Login works."
