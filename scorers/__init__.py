"""Custom MLflow scorers for evaluating Claude Code traces."""

from mlflow.genai.scorers import RelevanceToQuery, ConversationCompleteness

from .tool_count import tool_count
from .error_rate import error_rate
from .tool_anti_patterns import tool_anti_patterns
from .has_code_changes import has_code_changes
from .task_completion import task_completion
from .response_quality import response_quality
from .code_safety import code_safety
from .code_quality import code_quality

SCORERS_FAST = [
    tool_count,
    error_rate,
    tool_anti_patterns,
    has_code_changes,
]

SCORERS_FULL = SCORERS_FAST + [
    RelevanceToQuery(),
    ConversationCompleteness(),
    task_completion,
    response_quality,
    code_safety,
    code_quality,
]

__all__ = [
    "tool_count",
    "error_rate",
    "tool_anti_patterns",
    "has_code_changes",
    "task_completion",
    "response_quality",
    "code_safety",
    "code_quality",
    "SCORERS_FAST",
    "SCORERS_FULL",
]
