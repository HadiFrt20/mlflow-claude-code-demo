#!/usr/bin/env bash
# =============================================================================
# Tip 4: Automating Workflows with MLflow Skills
# =============================================================================
# Skills are packaged instructions that teach Claude Code how to perform
# specific MLflow workflows. Instead of manually explaining how to debug
# a trace or generate an evaluation report, skills encode that knowledge.
#
# The official mlflow/skills package includes:
#   - Trace analysis and debugging
#   - Agent evaluation setup
#   - Metrics querying and dashboards
#   - Error diagnosis from traces
#
# After installation, Claude Code becomes an MLflow expert out of the box.
# =============================================================================

set -euo pipefail

echo "=== Tip 4: Installing MLflow Skills for Claude Code ==="
echo ""

# Install official MLflow skills
echo "Installing mlflow/skills..."
echo "   Running: npx skills add mlflow/skills"
echo ""

npx skills add mlflow/skills

echo ""
echo "=== Skills Installed! ==="
echo ""
echo "Now you can ask Claude Code things like:"
echo '  • "Analyze the latest trace and tell me why it failed"'
echo '  • "Set up evaluation for my agent with custom scorers"'
echo '  • "What are the token usage trends for the last 20 sessions?"'
echo '  • "Debug this error trace and suggest a fix"'
echo ""
echo "The skills give Claude Code the MLflow-specific knowledge to"
echo "handle these requests without you having to explain the API."
