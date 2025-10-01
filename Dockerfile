# ---------- Stage 1: Builder ----------
FROM python:3.7-slim AS builder

WORKDIR /app

# system dependencies (if needed for pip builds)
RUN apt-get update && apt-get install -y --no-install-recommends \
    build-essential gcc && \
    rm -rf /var/lib/apt/lists/*

# copy requirements and build wheels
COPY requirements.txt .
RUN pip wheel --no-cache-dir --no-deps -r requirements.txt -w /wheels

# ---------- Stage 2: Runtime ----------
FROM python:3.7-slim

WORKDIR /app

# add non-root user
RUN groupadd -r webservice && useradd --no-log-init -r -g webservice webservice

# copy built wheels from builder
COPY --from=builder /wheels /wheels
RUN pip install --no-cache /wheels/*

# copy source code
COPY . .

USER webservice:webservice

EXPOSE 8050

ENTRYPOINT ["python", "GraphAnalysis.py"]
CMD ["obj_dependency_data.csv"]
