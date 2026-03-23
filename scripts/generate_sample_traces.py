#!/usr/bin/env python3
"""
Generate 5 fake MLflow traces with random tool names, token counts, and durations.

Required environment variables:
  DATABRICKS_HOST          — e.g. https://my-workspace.cloud.databricks.com
  MLFLOW_EXPERIMENT_NAME   — experiment to write traces to

Usage:
    python3 scripts/generate_sample_traces.py
"""

import os
import random
import sys
import time

import mlflow

os.environ.setdefault("MLFLOW_TRACKING_URI", "databricks")

if not os.environ.get("DATABRICKS_HOST"):
    print("Error: DATABRICKS_HOST is not set.")
    print("")
    print("  export DATABRICKS_HOST=https://your-workspace.cloud.databricks.com")
    print("")
    sys.exit(1)

EXPERIMENT_NAME = os.environ.get("MLFLOW_EXPERIMENT_NAME", "")
if not EXPERIMENT_NAME:
    print("Error: MLFLOW_EXPERIMENT_NAME is not set.")
    print("")
    print("  export MLFLOW_EXPERIMENT_NAME=/Users/you@company.com/claude-code-demo")
    print("")
    sys.exit(1)

TOOL_NAMES = ["Read", "Write", "Edit", "Bash", "Grep", "Glob", "Agent", "WebSearch"]
PROMPTS = [
    "Fix the bug in auth.py",
    "Refactor the database module",
    "Add unit tests for the API",
    "Explain how the caching layer works",
    "Create a new migration script",
]


def generate_trace(prompt: str, trace_index: int):
    """Create a single fake trace with random tool calls."""
    num_tools = random.randint(1, 6)
    tools = random.choices(TOOL_NAMES, k=num_tools)
    input_tokens = random.randint(500, 5000)
    output_tokens = random.randint(200, 3000)

    with mlflow.start_trace(name=f"sample-trace-{trace_index}") as trace:
        mlflow.update_current_trace(
            tags={
                "trace_type": "sample",
                "prompt": prompt,
            },
            metadata={
                "input_tokens": input_tokens,
                "output_tokens": output_tokens,
                "total_tokens": input_tokens + output_tokens,
                "model": "claude-sonnet-4-20250514",
            },
        )

        for tool_name in tools:
            duration_ms = random.randint(50, 2000)
            with mlflow.start_span(name=f"tool_{tool_name}", span_type="TOOL") as span:
                span.set_inputs({"tool": tool_name, "args": f"sample args for {tool_name}"})
                # Simulate work
                time.sleep(duration_ms / 5000)
                success = random.random() > 0.1  # 90% success rate
                span.set_outputs({
                    "success": success,
                    "duration_ms": duration_ms,
                })
                if not success:
                    span.set_status("ERROR")

        # Set the overall trace output
        mlflow.update_current_trace(
            metadata={
                "tools_used": tools,
                "num_tool_calls": len(tools),
            },
        )

    return trace


def main():
    mlflow.set_experiment(EXPERIMENT_NAME)
    print(f"Generating 5 sample traces in experiment: {EXPERIMENT_NAME}\n")

    for i, prompt in enumerate(PROMPTS):
        trace = generate_trace(prompt, i + 1)
        trace_id = trace.info.trace_id if hasattr(trace, "info") else "unknown"
        print(f"  Trace {i + 1}: {prompt[:40]}... -> {trace_id}")

    databricks_host = os.environ.get("DATABRICKS_HOST", "")
    print(f"\nDone! View traces at:")
    print(f"  {databricks_host}/#mlflow/experiments")


if __name__ == "__main__":
    main()
