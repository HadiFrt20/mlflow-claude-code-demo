from mlflow.entities import Feedback
from mlflow.genai.scorers import scorer

from ._helpers import count_tool_errors


@scorer
def error_rate(inputs, outputs, trace) -> Feedback:
    """What fraction of tool calls errored?"""
    errors, total = count_tool_errors(trace)
    if total == 0:
        return Feedback(value=0.0, rationale="No tool calls in trace")
    rate = round(errors / total, 3)
    return Feedback(
        value=rate,
        rationale=f"{errors} errors out of {total} tool calls",
    )
