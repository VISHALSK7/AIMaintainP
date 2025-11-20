import pandas as pd
import os
import joblib
import numpy as np

SCALER_PATH = os.path.join(os.path.dirname(__file__), "..", "models", "scaler.pkl")

def preprocess_csv(path):
    df = pd.read_csv(path)
    df = df.copy()
    # basic fill
    df.fillna(method="ffill", inplace=True)
    df.fillna(method="bfill", inplace=True)
    numeric = df.select_dtypes(include=['number'])
    if numeric.shape[1] >= 1:
        try:
            scaler = joblib.load(SCALER_PATH)
            numeric_scaled = scaler.transform(numeric)
            numeric = pd.DataFrame(numeric_scaled, columns=numeric.columns)
        except Exception:
            numeric = (numeric - numeric.mean()) / (numeric.std().replace(0,1))
    for c in numeric.columns:
        df[c] = numeric[c]
    return df
