def retrieve_context(machine_id, message, top_k=3):
    return [
    "Last maintenance: changed oil on 2025-10-01",
    "Recent anomaly: spike in temperature on 2025-11-10",
    ][:top_k]