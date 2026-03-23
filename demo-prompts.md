# Demo Prompts for MLflow + Claude Code Tracing

Run these in Claude Code from the `mlflow-claude-code-demo` directory.
Each prompt exercises different tools so the traces are interesting to explore.

---

## Prompt 1: Simple file read (tests: Read tool)

```
Read the README.md and summarize the 5 tips in one sentence each
```

---

## Prompt 2: Code exploration (tests: Grep, Glob, Read)

```
Find all Python files in this project and tell me what custom MLflow scorers are defined
```

---

## Prompt 3: Code writing (tests: Write, Edit tools)

```
Create a file called sample_agent.py that uses the Anthropic SDK to build a simple Q&A agent that answers questions about Python
```

---

## Prompt 4: Bash + multi-tool (tests: Bash, Read, Edit)

```
Check what Python packages are installed in the .venv, then add any missing ones from pyproject.toml
```

---

## Prompt 5: Debugging workflow (tests: Read, Grep, Bash)

```
Read the .claude/mlflow/claude_tracing.log and tell me if there are any errors. Suggest fixes.
```

---

## Prompt 6: Multi-step task (tests: many tools, longer trace)

```
Create a new Python script called scripts/generate_sample_traces.py that uses MLflow's Python API to create 5 fake traces with random tool names, token counts, and durations. Make it runnable with python3.
```

---

## Prompt 7: Refactoring (tests: Read, Edit across files)

```
Refactor scripts/02_evaluate_traces.py to extract each scorer into its own file under a new scorers/ directory, and update the imports
```

---

## Prompt 8: Quick question (tests: minimal trace, fast response)

```
What does mlflow autolog claude do under the hood?
```

---

## After running these

1. Open your Databricks workspace:
   `${DATABRICKS_HOST}/#mlflow/experiments`

2. Find the `claude-code-demo` experiment under your user folder

3. Each prompt above = one trace. You can compare:
   - Token usage across simple vs complex prompts
   - Which tools fired for each task
   - Latency per tool call
   - Whether the agent completed the task successfully
