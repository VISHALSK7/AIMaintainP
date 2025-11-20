import os
import sys
from flask import Flask, request, jsonify, send_from_directory
from flask_cors import CORS
from dotenv import load_dotenv

# Load environment variables
load_dotenv()

# Fix utils import path
BACKEND_DIR = os.path.dirname(os.path.abspath(__file__))
if BACKEND_DIR not in sys.path:
    sys.path.append(BACKEND_DIR)

UTILS_DIR = os.path.join(BACKEND_DIR, "utils")
if UTILS_DIR not in sys.path:
    sys.path.append(UTILS_DIR)

# Import chatbot + report generator
from utils.chatbot import ask_ai
from utils.report_generator import generate_report

app = Flask(__name__)
CORS(app)

# === GROQ CONFIG ===
GROQ_API_KEY = os.getenv("GROQ_API_KEY")
MODEL_NAME = os.getenv("GROQ_MODEL", "llama3-8b-8192")

if not GROQ_API_KEY:
    raise Exception("❌ GROQ_API_KEY missing in .env")

print(f"Loaded GROQ_API_KEY: {GROQ_API_KEY[:6]}********")
print(f"Loaded GROQ_MODEL: {MODEL_NAME}")


@app.route("/api/chat", methods=["POST"])
def chat_api():
    data = request.get_json()
    user_message = data.get("message", "")

    try:
        reply = ask_ai(user_message)
        print("AI Reply:", reply)   # <-- ADD THIS LINE FOR DEBUG
        return jsonify({"reply": reply})
    except Exception as e:
        print("Chatbot Error:", e)
        return jsonify({"reply": f"Bot error: {str(e)}"}), 500



@app.route("/api/upload", methods=["POST"])
def upload_csv():
    file = request.files.get("file")

    if not file:
        return jsonify({"error": "No file uploaded"}), 400

    uploads_dir = os.path.join(BACKEND_DIR, "uploads")
    os.makedirs(uploads_dir, exist_ok=True)

    csv_path = os.path.join(uploads_dir, file.filename)
    file.save(csv_path)

    pdf_name, pdf_path = generate_report(csv_path)

    return jsonify({
        "message": "Report generated",
        "report_url": f"/api/download_report?file={pdf_name}",
        "report_filename": pdf_name
    })


@app.route("/api/download_report", methods=["GET"])
def download_file():
    file = request.args.get("file")
    reports_dir = os.path.join(BACKEND_DIR, "reports")

    return send_from_directory(reports_dir, file, as_attachment=True)


@app.route("/")
def home():
    return "Backend Running ✔ (GROQ Enabled)"


if __name__ == "__main__":
    app.run(host="0.0.0.0", port=5000)
