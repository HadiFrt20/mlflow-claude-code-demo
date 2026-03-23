"""
Custom stop hook that routes traces to Unity Catalog.

The default mlflow stop_hook_handler only sets tracking URI and experiment,
but doesn't configure the UC tracing destination. This wrapper adds that.
"""
import os
import mlflow
from mlflow.entities import UCSchemaLocation

# Set UC destination before the hook handler runs
destination = os.environ.get("MLFLOW_TRACING_DESTINATION", "")
if destination and "." in destination:
    catalog, schema = destination.split(".", 1)
    mlflow.tracing.set_destination(
        destination=UCSchemaLocation(
            catalog_name=catalog,
            schema_name=schema,
        )
    )

from mlflow.claude_code.hooks import stop_hook_handler
stop_hook_handler()
