from mlflow.entities import Feedback
from mlflow.genai.scorers import scorer


@scorer
def tool_anti_patterns(inputs, outputs, trace) -> Feedback:
    """Did the agent misuse Bash for things Read/Grep can do?"""
    anti_patterns = []

    if hasattr(trace, "search_spans"):
        for span in trace.search_spans(span_type="TOOL"):
            if "Bash" in span.name:
                inp = str(span.inputs) if span.inputs else ""
                if any(p in inp for p in ["cat ", "head ", "tail ", "grep ", "find "]):
                    anti_patterns.append(inp[:80])
    else:
        spans = trace.get("spans", []) if isinstance(trace, dict) else []
        for s in spans:
            attrs = s.get("attributes", {})
            if "TOOL" in str(attrs.get("mlflow.spanType", "")) and "Bash" in s.get("name", ""):
                inp = str(attrs.get("mlflow.spanInputs", ""))
                if any(p in inp for p in ["cat ", "head ", "tail ", "grep ", "find "]):
                    anti_patterns.append(inp[:80])

    if not anti_patterns:
        return Feedback(value=1.0, rationale="No anti-patterns detected")
    return Feedback(
        value=0.0,
        rationale=f"Found {len(anti_patterns)} anti-patterns: {'; '.join(anti_patterns[:2])}",
    )
