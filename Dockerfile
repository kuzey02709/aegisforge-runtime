# AEGISFORGE-RUNTIME container image.
# Deterministic security controls run fully offline; no cloud service is required.
FROM python:3.12-slim

ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1 \
    PIP_NO_CACHE_DIR=1 \
    AEGISFORGE_HOST=0.0.0.0 \
    AEGISFORGE_PORT=8080

WORKDIR /app

# Create a non-root runtime user and a writable data directory for audit logs.
RUN groupadd --system app \
    && useradd --system --gid app --home-dir /app --shell /usr/sbin/nologin app \
    && mkdir -p /data \
    && chown -R app:app /data /app

COPY pyproject.toml README.md LICENSE ./
COPY aegisforge ./aegisforge

RUN pip install --no-cache-dir --upgrade pip \
    && pip install --no-cache-dir .

USER app
EXPOSE 8080

HEALTHCHECK --interval=30s --timeout=5s --start-period=10s --retries=3 \
    CMD python -c "import sys, urllib.request; r = urllib.request.urlopen('http://127.0.0.1:8080/health', timeout=3); sys.exit(0 if r.status == 200 else 1)"

CMD ["uvicorn", "aegisforge.api.app:create_app", "--factory", "--host", "0.0.0.0", "--port", "8080"]
