"""Shared helper functions for scorers."""


def get_tool_names(trace):
    """Extract tool names from trace spans.

    Works with both mlflow.entities.Trace objects and raw dicts.
    """
    if hasattr(trace, "search_spans"):
        # mlflow.entities.Trace object
        tool_spans = trace.search_spans(span_type="TOOL")
        return [span.name.replace("tool_", "") for span in tool_spans]

    # Raw dict fallback (e.g., from DataFrame)
    spans = trace.get("spans", []) if isinstance(trace, dict) else []
    tools = []
    for s in spans:
        attrs = s.get("attributes", {})
        span_type = attrs.get("mlflow.spanType", "")
        if "TOOL" in str(span_type):
            tools.append(s.get("name", "").replace("tool_", ""))
    return tools


def has_code_activity(trace):
    """Check if trace involves code writing/editing (not just chat)."""
    code_tools = {"Edit", "Write", "Bash", "NotebookEdit"}
    tools = get_tool_names(trace)
    return bool(code_tools & set(tools))


def count_tool_errors(trace):
    """Count tool spans that errored."""
    if hasattr(trace, "search_spans"):
        tool_spans = trace.search_spans(span_type="TOOL")
        total = len(tool_spans)
        errors = sum(
            1 for span in tool_spans
            if span.status and span.status.status_code == "ERROR"
        )
        return errors, total

    # Raw dict fallback
    spans = trace.get("spans", []) if isinstance(trace, dict) else []
    errors = 0
    total = 0
    for s in spans:
        attrs = s.get("attributes", {})
        if "TOOL" in str(attrs.get("mlflow.spanType", "")):
            total += 1
            status = s.get("status", {})
            if status.get("code", "") == "STATUS_CODE_ERROR":
                errors += 1
    return errors, total
