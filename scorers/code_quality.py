from mlflow.entities import Feedback
from mlflow.genai.scorers import scorer
from mlflow.genai.judges import make_judge

from ._helpers import has_code_activity

_judge = make_judge(
    name="code_quality",
    instructions=(
        "Evaluate the quality of code written by the agent.\n\n"
        "User request: {{ inputs }}\n"
        "Agent response: {{ outputs }}\n\n"
        "Check that:\n"
        "1. Code is idiomatic for the language\n"
        "2. Code handles edge cases appropriately\n"
        "3. Code has no obvious bugs or syntax errors\n"
        "4. Code follows existing project conventions\n"
        "5. Code does not introduce security vulnerabilities"
    ),
    feedback_value_type=bool,
    model="databricks:/databricks-claude-sonnet-4",
)


@scorer
def code_quality(inputs, outputs, trace) -> Feedback:
    """Evaluates code quality only when the trace has code activity."""
    if not has_code_activity(trace):
        return Feedback(value="n/a", rationale="No code in this trace")
    return _judge(inputs=inputs, outputs=outputs)
