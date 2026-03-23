#!/usr/bin/env bash
# =============================================================================
# Tip 3: Using MLflow as a Tool
# =============================================================================
# MLflow can be used as a tool by Claude Code in two ways:
#
#   A) MCP Server — Structured tool access (search traces, log feedback, etc.)
#   B) CLI — Ad-hoc or scripted workflows (more flexible)
#
# This script demonstrates both approaches using Databricks-hosted MLflow.
#
# Required environment variables:
#   DATABRICKS_HOST       — e.g. https://my-workspace.cloud.databricks.com
# =============================================================================

set -euo pipefail

DEMO_DIR="$(cd "$(dirname "$0")/.." && pwd)"
export MLFLOW_TRACKING_URI="databricks"

if [ -z "${DATABRICKS_HOST:-}" ]; then
    echo "Error: DATABRICKS_HOST is not set."
    echo ""
    echo "  export DATABRICKS_HOST=https://your-workspace.cloud.databricks.com"
    echo ""
    exit 1
fi

export DATABRICKS_HOST

echo "=== Tip 3: Using MLflow as a Tool for Claude Code ==="
echo ""

# ---- Part A: MCP Server Setup ----
echo "--- Part A: MCP Server Configuration ---"
echo ""
echo "To give Claude Code structured access to Databricks MLflow, add this to"
echo ".claude/settings.json in your project:"
echo ""
cat "${DEMO_DIR}/configs/claude_settings_mcp.json.template"
echo ""
echo "This enables Claude Code to:"
echo "  * Search and analyze traces in your Databricks workspace"
echo "  * Log feedback on trace quality"
echo "  * Query experiment metrics"
echo "  * Manage experiments and runs"
echo ""

# Copy config if .claude dir exists and user wants it
if [ -d "${DEMO_DIR}/.claude" ]; then
    echo "Installing MCP config to ${DEMO_DIR}/.claude/settings.json..."
    if [ -f "${DEMO_DIR}/.claude/settings.json" ]; then
        echo "  (existing settings.json found -- please merge manually)"
    else
        # Generate from template with actual DATABRICKS_HOST
        python3 -c "
import json
with open('${DEMO_DIR}/configs/claude_settings_mcp.json.template') as f:
    content = f.read()
content = content.replace('\${DATABRICKS_HOST}', '${DATABRICKS_HOST}')
with open('${DEMO_DIR}/.claude/settings.json', 'w') as f:
    f.write(content)
"
        echo "  Installed"
    fi
fi

echo ""
echo "--- Part B: CLI Examples ---"
echo ""
echo "Claude Code can also use the MLflow CLI directly."
echo "All commands below target: ${DATABRICKS_HOST}"
echo ""

echo "1. Search traces:"
echo "   MLFLOW_TRACKING_URI=databricks mlflow traces search -e claude-code-demo --max-results 5"
echo ""

echo "2. Describe a specific run:"
echo "   MLFLOW_TRACKING_URI=databricks mlflow runs describe -r <run-id>"
echo ""

echo "3. List deployed model endpoints:"
echo "   MLFLOW_TRACKING_URI=databricks mlflow deployments list-endpoints"
echo ""

echo "4. Search experiments:"
echo "   MLFLOW_TRACKING_URI=databricks mlflow experiments search"
echo ""

# Try running a real command against Databricks
echo "--- Live Demo (connecting to Databricks) ---"
echo ""
echo "Searching experiments on ${DATABRICKS_HOST}..."
mlflow experiments search 2>/dev/null | head -20 || echo "  (could not connect -- check 'databricks auth login')"
