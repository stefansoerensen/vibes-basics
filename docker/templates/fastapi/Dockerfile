# Multi-stage Dockerfile für FastAPI Apps
# VIBES-Framework optimiert

# Development Stage
FROM python:3.11-slim AS dev
WORKDIR /app
RUN apt-get update && apt-get install -y git && rm -rf /var/lib/apt/lists/*
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt
COPY . .
CMD ["uvicorn", "main:app", "--host", "0.0.0.0", "--port", "8000", "--reload"]

# Builder Stage
FROM python:3.11-slim AS builder
WORKDIR /app
COPY requirements.txt .
RUN pip install --no-cache-dir --user -r requirements.txt

# Production Stage
FROM python:3.11-slim AS prod
WORKDIR /app
RUN useradd -m -u 1001 apiuser
COPY --from=builder /root/.local /home/apiuser/.local
COPY --chown=apiuser:apiuser . .
USER apiuser
ENV PATH=/home/apiuser/.local/bin:$PATH
EXPOSE 8000
CMD ["uvicorn", "main:app", "--host", "0.0.0.0", "--port", "8000"]
