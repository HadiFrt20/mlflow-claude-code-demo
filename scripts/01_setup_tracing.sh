#!/usr/bin/env bash
# =============================================================================
# Tip 1: Monitoring Claude Code Usage Patterns
# =============================================================================
# This script sets up MLflow tracing for Claude Code sessions,
# sending traces to Databricks-hosted MLflow.
#
# Required environment variables:
#   DATABRICKS_HOST       — e.g. https://my-workspace.cloud.databricks.com
#
# What gets captured:
#   - Input text passed to Claude Code
#   - Context changes during the session
#   - Tool usage (file reads, edits, bash commands, etc.)
#   - Token counts (input/output/total)
#   - Latency per tool call and overall session
#   - Errors and permission blocks
# =============================================================================

set -euo pipefail

DEMO_DIR="$(cd "$(dirname "$0")/.." && pwd)"

if [ -z "${DATABRICKS_HOST:-}" ]; then
    echo "Error: DATABRICKS_HOST is not set."
    echo ""
    echo "  export DATABRICKS_HOST=https://your-workspace.cloud.databricks.com"
    echo ""
    exit 1
fi

echo "=== Tip 1: Setting Up MLflow Tracing for Claude Code ==="
echo ""
echo "Tracking server: ${DATABRICKS_HOST} (Databricks-hosted MLflow)"
echo ""

# Verify Databricks auth
echo "1. Verifying Databricks authentication..."
if databricks auth describe 2>/dev/null | grep -q "authenticated"; then
    echo "   Authenticated to Databricks"
else
    echo "   Authenticating..."
    databricks auth login --host "${DATABRICKS_HOST}" 2>/dev/null || true
fi
echo ""

# Enable Claude Code autologging pointed at Databricks
echo "2. Enabling Claude Code tracing..."
echo "   Running: mlflow autolog claude -d ${DEMO_DIR} -u databricks"
mlflow autolog claude -d "${DEMO_DIR}" \
    -u "databricks" \
    -n "claude-code-demo"

echo ""
echo "=== Tracing is now active! ==="
echo ""
echo "Next steps:"
echo "  - Use Claude Code in this project directory as normal"
echo "  - Open ${DATABRICKS_HOST}/#mlflow/experiments to see traces"
echo "  - Run 'mlflow autolog claude --status' to verify configuration"
echo "  - Run 'mlflow autolog claude --disable' to stop tracing"
