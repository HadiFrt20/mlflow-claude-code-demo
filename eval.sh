#!/usr/bin/env bash
# =============================================================================
# Run MLflow evaluations on Claude Code traces
# =============================================================================
# Reads the experiment name from .claude/settings.json (set by setup.sh)
# and runs scorers against all traces in that experiment.
#
# Required environment variables:
#   DATABRICKS_HOST       — set by setup.sh or manually
#
# Optional environment variables:
#   MLFLOW_TRACING_SQL_WAREHOUSE_ID — SQL warehouse for LLM judges
#
# Usage:
#   ./eval.sh                   # full mode (code scorers + LLM judges)
#   ./eval.sh fast              # fast mode (code scorers only, no LLM cost)
#   ./eval.sh full 50           # full mode, up to 50 traces
#   ./eval.sh full 20 /Users/user@co.com/other-experiment  # custom experiment
# =============================================================================

set -euo pipefail

DEMO_DIR="$(cd "$(dirname "$0")" && pwd)"
MODE="${1:-full}"
MAX_TRACES="${2:-20}"
EXPERIMENT_OVERRIDE="${3:-}"

# Activate venv
if [ -f "${DEMO_DIR}/.venv/bin/activate" ]; then
    source "${DEMO_DIR}/.venv/bin/activate"
else
    echo "Error: .venv not found. Run ./setup.sh first."
    exit 1
fi

# Read experiment name from settings.json or use override
if [ -n "${EXPERIMENT_OVERRIDE}" ]; then
    EXPERIMENT_NAME="${EXPERIMENT_OVERRIDE}"
else
    EXPERIMENT_NAME=$(python3 -c "
import json
with open('${DEMO_DIR}/.claude/settings.json') as f:
    s = json.load(f)
print(s.get('environment', {}).get('MLFLOW_EXPERIMENT_NAME', ''))
" 2>/dev/null)
fi

if [ -z "${EXPERIMENT_NAME}" ]; then
    echo "Error: No experiment name found. Run ./setup.sh first."
    exit 1
fi

# Read DATABRICKS_HOST from settings.json if not in env
if [ -z "${DATABRICKS_HOST:-}" ]; then
    DATABRICKS_HOST=$(python3 -c "
import json
with open('${DEMO_DIR}/.claude/settings.json') as f:
    s = json.load(f)
# Try mcpServers env first, then top-level environment
mcp = s.get('mcpServers', {}).get('mlflow-mcp', {}).get('env', {})
print(mcp.get('DATABRICKS_HOST', s.get('environment', {}).get('DATABRICKS_HOST', '')))
" 2>/dev/null)
fi

if [ -z "${DATABRICKS_HOST:-}" ]; then
    echo "Error: DATABRICKS_HOST is not set and could not be read from .claude/settings.json."
    echo ""
    echo "  export DATABRICKS_HOST=https://your-workspace.cloud.databricks.com"
    echo ""
    exit 1
fi

echo ""
echo "╔═══════════════════════════════════════════════════════════════╗"
echo "║   MLflow Evaluation: Claude Code Traces                      ║"
echo "╚═══════════════════════════════════════════════════════════════╝"
echo ""
echo "  Experiment:  ${EXPERIMENT_NAME}"
echo "  Mode:        ${MODE} ($([ "${MODE}" = "fast" ] && echo "code scorers only" || echo "code scorers + LLM judges"))"
echo "  Max traces:  ${MAX_TRACES}"
echo ""

# Read SQL warehouse ID from settings.json if not in env
if [ -z "${MLFLOW_TRACING_SQL_WAREHOUSE_ID:-}" ]; then
    SQL_WAREHOUSE_ID=$(python3 -c "
import json
with open('${DEMO_DIR}/.claude/settings.json') as f:
    s = json.load(f)
print(s.get('environment', {}).get('MLFLOW_TRACING_SQL_WAREHOUSE_ID', ''))
" 2>/dev/null)
else
    SQL_WAREHOUSE_ID="${MLFLOW_TRACING_SQL_WAREHOUSE_ID}"
fi

# Run evaluation
export MLFLOW_TRACKING_URI="databricks"
export DATABRICKS_HOST

if [ -n "${SQL_WAREHOUSE_ID}" ]; then
    export MLFLOW_TRACING_SQL_WAREHOUSE_ID="${SQL_WAREHOUSE_ID}"
fi

python3 -c "
import os, sys
sys.path.insert(0, '${DEMO_DIR}')
os.environ['MLFLOW_TRACKING_URI'] = 'databricks'

import mlflow
from scorers import SCORERS_FAST, SCORERS_FULL

experiment_name = '${EXPERIMENT_NAME}'
mode = '${MODE}'
max_traces = ${MAX_TRACES}

scorers = SCORERS_FULL if mode == 'full' else SCORERS_FAST

mlflow.set_experiment(experiment_name)
experiment = mlflow.get_experiment_by_name(experiment_name)
if experiment is None:
    print(f'Experiment not found: {experiment_name}')
    print('Run ./setup.sh first, then use Claude Code to generate traces.')
    sys.exit(1)

traces = mlflow.search_traces(
    experiment_ids=[experiment.experiment_id],
    max_results=max_traces,
)
print(f'Found {len(traces)} trace(s)')

if len(traces) == 0:
    print('No traces yet. Use Claude Code in this directory first.')
    sys.exit(0)

print(f'Running {len(scorers)} scorers ({mode} mode)...')
print()

results = mlflow.genai.evaluate(data=traces, scorers=scorers)

# Print metrics
client = mlflow.MlflowClient()
run_id = results.run_id if hasattr(results, 'run_id') else None
if run_id:
    run = client.get_run(run_id)
    print()
    print('=== Results ===')
    for k, v in sorted(run.data.metrics.items()):
        label = k.replace('/mean', '')
        if isinstance(v, float) and v == int(v):
            print(f'  {label}: {int(v)}')
        else:
            print(f'  {label}: {v}')
    print()
    databricks_host = os.environ.get('DATABRICKS_HOST', '')
    print(f'View: {databricks_host}/ml/experiments/{experiment.experiment_id}/traces')
else:
    print('Evaluation complete. Check the MLflow UI for results.')
"
