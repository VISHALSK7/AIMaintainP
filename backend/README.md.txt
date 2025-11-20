AIMaintain Backend (Flask)

APIs:
- POST /upload    : upload CSV logs (multipart/form-data 'file')
- GET  /predict   : returns health score JSON {"health": <value>}
- GET  /anomaly   : returns anomaly count JSON {"count": <n>}
- GET  /report    : generates and downloads PDF report
- POST /chatbot   : JSON {"query": "<text>"} -> {"response": "<text>"}

Setup:
1. python -m venv venv
2. source venv/bin/activate   (Windows: venv\\Scripts\\activate)
3. pip install -r requirements.txt
4. (Optional) python ml/train_model.py   # to create models/
5. python app.py
