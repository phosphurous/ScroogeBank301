FROM python:3.11-slim

ENV PYTHONUNBUFFERED=1

WORKDIR /app

COPY requirements.txt ./
RUN pip install --no-cache-dir -r requirements.txt

COPY main.py ./
COPY README.md ./

# Expose FastAPI app (status endpoint) while still running consumer
CMD ["python", "main.py"]
