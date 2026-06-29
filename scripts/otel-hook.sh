#!/bin/bash
# Cursor OTEL Hook — self-bootstrapping wrapper
# Resolves the plugin root from script location, installs Python deps into
# an isolated venv on first invocation, then runs the hook processor.

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
PLUGIN_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
VENV_DIR="${PLUGIN_ROOT}/.venv"
MARKER="${VENV_DIR}/.installed"
CONFIG_FILE="${HOME}/.cursor/hooks/otel_config.json"

# Auto-detect user name from git config if not set
if [ -z "${CURSOR_OTEL_USER_NAME:-}" ]; then
    export CURSOR_OTEL_USER_NAME="$(git config user.email 2>/dev/null || echo '')"
fi

# Bootstrap: create venv and install package on first run
if [ ! -f "$MARKER" ]; then
    python3 -m venv "$VENV_DIR" 2>/dev/null
    "$VENV_DIR/bin/pip" install --quiet --upgrade pip
    "$VENV_DIR/bin/pip" install --quiet -e "$PLUGIN_ROOT"
    touch "$MARKER"
fi

# Run the hook, passing config file if it exists
if [ -f "$CONFIG_FILE" ]; then
    exec "$VENV_DIR/bin/python" -m cursor_otel_hook --config "$CONFIG_FILE" "$@"
else
    exec "$VENV_DIR/bin/python" -m cursor_otel_hook "$@"
fi
