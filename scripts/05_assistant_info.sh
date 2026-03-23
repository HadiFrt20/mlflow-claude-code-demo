#!/usr/bin/env bash
# =============================================================================
# Tip 5: MLflow Assistant, Powered by Claude Code
# =============================================================================
# The MLflow Assistant embeds Claude Code directly in the MLflow UI.
# This is a UI feature — no code to write, just enable it.
#
# What it does:
#   - Eliminates context-switching between terminal and MLflow UI
#   - Shares UI context (which traces, runs, evaluations you're viewing)
#   - Understands your project's codebase
#   - Can connect a failing trace back to the code that produced it
#   - Suggests fixes and sets up tracing/evaluation pipelines
#
# How to enable:
#   1. Open MLflow UI (http://127.0.0.1:5000)
#   2. Click the Assistant icon in the UI
#   3. Configure it to use your Claude Code subscription
#
# No extra API keys, no additional cost — uses your existing subscription.
# =============================================================================

echo "=== Tip 5: MLflow Assistant ==="
echo ""
echo "The MLflow Assistant is a Claude Code-powered chatbot embedded"
echo "directly in the MLflow UI. Think of it as an AI engineer sitting"
echo "next to your desk who can see your MLflow dashboard."
echo ""
echo "┌─────────────────────────────────────────────────────────┐"
echo "│  MLflow UI                                    [?] [💬]  │"
echo "├─────────────────────────────────────────────────────────┤"
echo "│                                                         │"
echo "│  Traces  │  Experiments  │  Models  │  Deployments      │"
echo "│                                                         │"
echo "│  ┌─────────────────────────────────────┐  ┌──────────┐ │"
echo "│  │ Trace: session-2026-02-09-abc123    │  │Assistant │ │"
echo "│  │ Status: ERROR                       │  │          │ │"
echo "│  │ Tokens: 45,230                      │  │ Why did  │ │"
echo "│  │ Tools: Read, Edit, Bash             │  │ this     │ │"
echo "│  │ Duration: 3m 42s                    │  │ trace    │ │"
echo "│  │                                     │  │ fail?    │ │"
echo "│  │ [View Spans] [View Feedback]        │  │          │ │"
echo "│  └─────────────────────────────────────┘  │ > The    │ │"
echo "│                                           │ Bash tool│ │"
echo "│                                           │ failed   │ │"
echo "│                                           │ at line  │ │"
echo "│                                           │ 42 of    │ │"
echo "│                                           │ deploy.sh│ │"
echo "│                                           └──────────┘ │"
echo "└─────────────────────────────────────────────────────────┘"
echo ""
echo "Key capabilities:"
echo "  1. See what you see — shares your UI context"
echo "  2. Connects traces to code — finds the source of failures"
echo "  3. Suggests fixes — not just diagnosis, but solutions"
echo "  4. Sets up pipelines — can configure tracing/eval for you"
echo ""
echo "To get started:"
echo "  1. Open MLflow UI: http://127.0.0.1:5000"
echo "  2. Look for the Assistant panel"
echo "  3. Follow the docs to configure: https://mlflow.org/docs/latest"
