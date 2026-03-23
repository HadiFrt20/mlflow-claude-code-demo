"""
Tip 1 (SDK variant): Tracing Claude Agent SDK with MLflow
=========================================================

If you're using Claude programmatically via the Claude Agent SDK,
you can enable tracing with two lines of Python instead of the CLI.

This is useful for:
  - Custom agent pipelines
  - Automated testing harnesses
  - CI/CD integration testing

Required environment variables:
  DATABRICKS_HOST       — e.g. https://my-workspace.cloud.databricks.com
  MLFLOW_EXPERIMENT_NAME — experiment name (optional, defaults to claude-sdk-traces)
"""

import asyncio
import os
import sys

import mlflow.anthropic

# Point to Databricks-hosted MLflow
os.environ.setdefault("MLFLOW_TRACKING_URI", "databricks")

if not os.environ.get("DATABRICKS_HOST"):
    print("Error: DATABRICKS_HOST is not set.")
    print("")
    print("  export DATABRICKS_HOST=https://your-workspace.cloud.databricks.com")
    print("")
    sys.exit(1)

# Enable automatic tracing — every ClaudeSDKClient call gets logged
mlflow.anthropic.autolog()

experiment_name = os.environ.get("MLFLOW_EXPERIMENT_NAME", "claude-sdk-traces")
mlflow.set_experiment(experiment_name)


async def main():
    """Run a sample Claude Agent SDK session with tracing enabled."""
    from claude_agent_sdk import ClaudeSDKClient

    async with ClaudeSDKClient() as client:
        # This query will be fully traced in MLflow
        await client.query("List all Python files in the current directory")

        async for message in client.receive_response():
            print(message)

    print("\nTrace logged to MLflow. Open the UI to inspect it.")


if __name__ == "__main__":
    asyncio.run(main())
