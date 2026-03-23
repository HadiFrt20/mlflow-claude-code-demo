from mlflow.entities import Feedback
from mlflow.genai.scorers import scorer

from ._helpers import get_tool_names, has_code_activity


@scorer
def has_code_changes(inputs, outputs, trace) -> Feedback:
    """Did this trace involve actual code changes (Edit/Write/Bash)?"""
    has_code = has_code_activity(trace)
    tools = get_tool_names(trace)
    return Feedback(
        value=1.0 if has_code else 0.0,
        rationale=f"Code tools: {[t for t in tools if t in ('Edit','Write','Bash','NotebookEdit')]}" if has_code else "No code changes — chat only",
    )
