import os
from groq import Groq

GROQ_API_KEY = os.getenv("GROQ_API_KEY")

if not GROQ_API_KEY:
    raise Exception("❌ GROQ_API_KEY missing in .env file")

client = Groq(api_key=GROQ_API_KEY)

MODEL_NAME = os.getenv("GROQ_MODEL", "llama-3.3-70b-versatile")

def ask_ai(message: str) -> str:
    try:
        response = client.chat.completions.create(
            model=MODEL_NAME,
            messages=[
                {"role": "system", "content": "You are a maintenance assistant."},
                {"role": "user", "content": message},
            ],
            max_tokens=200
        )

        return response.choices[0].message.content   # <-- correct
    except Exception as e:
        print("Chatbot Error:", e)
        return "Bot error. Try again."
