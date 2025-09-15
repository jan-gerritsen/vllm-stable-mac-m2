# pip install openai>=1.40
from openai import OpenAI

# Your vLLM OpenAI-compatible server
client = OpenAI(base_url="http://localhost:8000/v1", api_key="dummy-key")

# Discover the served model ID (often "/model" unless you set --served-model-name)
model_id = client.models.list().data[0].id
print("Using model:", model_id)

# Simple chat completion
resp = client.chat.completions.create(
    model=model_id,
    messages=[
        {"role": "system", "content": "You are a helpful assistant."},
        {"role": "user", "content": "In one sentence, explain what TinyLlama is."}
    ],
    temperature=0.2,
    max_tokens=64,
)

print("Reply:", resp.choices[0].message.content.strip())
