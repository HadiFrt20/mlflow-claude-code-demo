from mlflow.genai.scorers import Guidelines

response_quality = Guidelines(
    name="response_quality",
    guidelines=[
        "The response should directly address what was asked",
        "The response should be clear and well-structured",
        "The response should not repeat back the user's question",
        "The response should not over-explain obvious things",
    ],
)
