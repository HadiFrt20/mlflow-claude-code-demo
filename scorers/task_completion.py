from mlflow.genai.scorers import Guidelines

task_completion = Guidelines(
    name="task_completion",
    guidelines=[
        "The agent should actually DO what was asked, not just explain how to do it",
        "If asked to create a file, the agent must create it (not just show code)",
        "If asked to fix a bug, the agent must edit the code (not just explain the fix)",
        "The agent should not leave placeholder values like TODO unless asked",
    ],
)
