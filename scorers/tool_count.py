from mlflow.entities import Feedback
from mlflow.genai.scorers import scorer

from ._helpers import get_tool_names


@scorer
def tool_count(inputs, outputs, trace) -> Feedback:
    """How many tools did the agent use? More tools = more action."""
    tools = get_tool_names(trace)
    return Feedback(
        value=len(tools),
        rationale=f"Tools used: {tools}",
    )
