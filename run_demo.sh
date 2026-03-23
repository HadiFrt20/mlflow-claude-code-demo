#!/usr/bin/env bash
# =============================================================================
# MLflow + Claude Code Demo Runner
# =============================================================================
# Runs through all 5 tips from the blog post:
# "5 Tips to Get More Out of Your Claude Code with MLflow"
#
# Required environment variables:
#   DATABRICKS_HOST       — e.g. https://my-workspace.cloud.databricks.com
#
# Usage:
#   ./run_demo.sh          # Run all tips interactively
#   ./run_demo.sh 1        # Run only Tip 1
#   ./run_demo.sh 2        # Run only Tip 2
#   ...
# =============================================================================

set -euo pipefail

DEMO_DIR="$(cd "$(dirname "$0")" && pwd)"

# Activate venv if it exists
if [ -f "${DEMO_DIR}/.venv/bin/activate" ]; then
    source "${DEMO_DIR}/.venv/bin/activate"
fi

# Validate required env vars
if [ -z "${DATABRICKS_HOST:-}" ]; then
    echo "Error: DATABRICKS_HOST is not set."
    echo ""
    echo "  export DATABRICKS_HOST=https://your-workspace.cloud.databricks.com"
    echo ""
    exit 1
fi

# Point to Databricks-hosted MLflow
export MLFLOW_TRACKING_URI="databricks"
export DATABRICKS_HOST

TIP=${1:-all}

banner() {
    echo ""
    echo "╔═══════════════════════════════════════════════════════════╗"
    echo "║  $1"
    echo "╚═══════════════════════════════════════════════════════════╝"
    echo ""
}

wait_for_enter() {
    echo ""
    read -rp "Press Enter to continue to the next tip... "
    echo ""
}

run_tip_1() {
    banner "Tip 1: Monitoring Claude Code Usage Patterns"
    echo "This sets up MLflow tracing for all Claude Code sessions."
    echo "Traces are sent to: ${DATABRICKS_HOST}"
    echo ""
    echo "Command: mlflow autolog claude -u databricks"
    echo ""
    echo "What gets captured:"
    echo "  * Input prompts and context"
    echo "  * Tool calls (Read, Edit, Bash, Grep, etc.)"
    echo "  * Token usage (input/output/total)"
    echo "  * Latency per operation"
    echo "  * Errors and permission blocks"
    echo ""
    echo "To start: ./scripts/01_setup_tracing.sh"
    echo "For SDK:  python3 scripts/01b_trace_with_sdk.py"
    echo ""
    echo "View traces: ${DATABRICKS_HOST}/#mlflow/experiments"
}

run_tip_2() {
    banner "Tip 2: Measuring How Claude Code Performs"
    echo "Once traces exist, evaluate them with custom scorers + LLM judges."
    echo ""
    echo "Custom scorers in this demo:"
    echo "  * tool_recall    -- Did the agent use the expected tools?"
    echo "  * permission_block -- How many operations were blocked?"
    echo "  * token_efficiency -- Tools per 1K tokens (action vs. talk)"
    echo ""
    echo "Built-in LLM judges:"
    echo "  * ConversationCompleteness -- Did the agent finish the task?"
    echo "  * RelevanceToQuery         -- Was the response on-topic?"
    echo ""
    python3 "${DEMO_DIR}/scripts/02_evaluate_traces.py"
}

run_tip_3() {
    banner "Tip 3: Using MLflow as a Tool"
    echo "Give Claude Code direct access to MLflow via MCP or CLI."
    echo ""
    bash "${DEMO_DIR}/scripts/03_mlflow_as_tool.sh"
}

run_tip_4() {
    banner "Tip 4: Automating Workflows with MLflow Skills"
    echo "Install pre-packaged MLflow skills so Claude Code can handle"
    echo "trace analysis, evaluation, metrics queries, and debugging."
    echo ""
    echo "Command: npx skills add mlflow/skills"
    echo ""
    echo "After installation, ask Claude Code:"
    echo '  * "Analyze the latest trace and tell me why it failed"'
    echo '  * "Set up evaluation for my agent with custom scorers"'
    echo '  * "What are the token usage trends?"'
    echo '  * "Debug this error trace and suggest a fix"'
}

run_tip_5() {
    banner "Tip 5: MLflow Assistant, Powered by Claude Code"
    bash "${DEMO_DIR}/scripts/05_assistant_info.sh"
}

# Main
echo ""
echo "╔═══════════════════════════════════════════════════════════════╗"
echo "║   5 Tips to Get More Out of Your Claude Code with MLflow     ║"
echo "║   Based on: mlflow.org/blog/mlflow-claude-code               ║"
echo "╚═══════════════════════════════════════════════════════════════╝"
echo ""

if [ "$TIP" = "all" ]; then
    run_tip_1; wait_for_enter
    run_tip_2; wait_for_enter
    run_tip_3; wait_for_enter
    run_tip_4; wait_for_enter
    run_tip_5
    echo ""
    echo "=== Demo Complete ==="
    echo "For the full blog post: https://mlflow.org/blog/mlflow-claude-code"
else
    case "$TIP" in
        1) run_tip_1 ;;
        2) run_tip_2 ;;
        3) run_tip_3 ;;
        4) run_tip_4 ;;
        5) run_tip_5 ;;
        *) echo "Usage: $0 [1|2|3|4|5|all]" ;;
    esac
fi
