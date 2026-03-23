"""
Tip 2: Measuring How Claude Code Performs
=========================================

Evaluates Claude Code traces with three categories of judges:

  A) Code scorers     — deterministic, fast, no LLM cost
  B) LLM judges       — guidelines-based (powered by Databricks model)

Code-related scorers only run when the trace contains code activity
(tool calls like Edit, Write, Bash). Conversational traces get skipped.

Scorers are defined in the scorers/ package.

Required environment variables:
  DATABRICKS_HOST          — e.g. https://my-workspace.cloud.databricks.com
  MLFLOW_EXPERIMENT_NAME   — experiment to evaluate (or pass as CLI arg)
"""

import os
import sys

import mlflow

# Allow importing the scorers package from the project root
sys.path.insert(0, os.path.join(os.path.dirname(__file__), ".."))

from scorers import SCORERS_FAST, SCORERS_FULL

# Point to Databricks-hosted MLflow
os.environ.setdefault("MLFLOW_TRACKING_URI", "databricks")

if not os.environ.get("DATABRICKS_HOST"):
    print("Error: DATABRICKS_HOST is not set.")
    print("")
    print("  export DATABRICKS_HOST=https://your-workspace.cloud.databricks.com")
    print("")
    sys.exit(1)


# ==========================================================================
# Run Evaluation
# ==========================================================================
def run_evaluation(
    experiment_name: str | None = None,
    max_traces: int = 20,
    mode: str = "full",
):
    """Load traces from MLflow and evaluate them.

    Args:
        experiment_name: MLflow experiment name. Falls back to MLFLOW_EXPERIMENT_NAME env var.
        mode: "fast" for code scorers only, "full" for code + LLM judges
    """
    if experiment_name is None:
        experiment_name = os.environ.get("MLFLOW_EXPERIMENT_NAME", "")

    if not experiment_name:
        print("Error: No experiment name provided.")
        print("Set MLFLOW_EXPERIMENT_NAME or pass as argument.")
        return

    print(f"=== Evaluating Claude Code Traces ({mode} mode) ===\n")

    scorers = SCORERS_FULL if mode == "full" else SCORERS_FAST

    # Set experiment
    mlflow.set_experiment(experiment_name)

    experiment = mlflow.get_experiment_by_name(experiment_name)
    if experiment is None:
        print(f"Experiment '{experiment_name}' not found.")
        print("Run setup.sh and use Claude Code first to generate traces.")
        return

    print(f"Experiment: {experiment_name}")
    traces = mlflow.search_traces(
        experiment_ids=[experiment.experiment_id],
        max_results=max_traces,
    )
    print(f"Found {len(traces)} traces")
    print(f"Running {len(scorers)} scorers...\n")

    if len(traces) == 0:
        print("No traces found. Use Claude Code in this project first.")
        return

    results = mlflow.genai.evaluate(
        data=traces,
        scorers=scorers,
    )

    print("\n=== Results ===")
    print(results.tables["eval_results"].to_string())
    databricks_host = os.environ.get("DATABRICKS_HOST", "")
    print(f"\nView in UI: {databricks_host}/ml/experiments/{experiment.experiment_id}/traces")


if __name__ == "__main__":
    import sys
    mode = sys.argv[1] if len(sys.argv) > 1 else "full"
    exp_name = sys.argv[2] if len(sys.argv) > 2 else None
    run_evaluation(experiment_name=exp_name, mode=mode)
