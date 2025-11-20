import pandas as pd
import numpy as np
from sklearn.ensemble import RandomForestClassifier
import joblib

# ---- Simulated training dataset ----
np.random.seed(42)

data_size = 1000

data = pd.DataFrame({
    'temperature': np.random.uniform(40, 120, data_size),
    'vibration': np.random.uniform(0.1, 5.0, data_size),
    'pressure': np.random.uniform(10, 80, data_size),
    'rpm': np.random.uniform(500, 5000, data_size),
})

# Simple rule-based failure simulation
data['failure'] = (
    (data['temperature'] > 90) |
    (data['vibration'] > 3.5) |
    (data['pressure'] < 20)
).astype(int)

# ---- Train ML model ----
X = data[['temperature', 'vibration', 'pressure', 'rpm']]
y = data['failure']

model = RandomForestClassifier()
model.fit(X, y)

# ---- Save model ----
joblib.dump(model, "models/failure_model.pkl")

print("Model trained and saved successfully at models/failure_model.pkl")
