FROM python:3.13-slim
ENV PYTHONUNBUFFERED=1 PYTHONIOENCODING=utf-8
WORKDIR /app
RUN apt-get update && apt-get install -y --no-install-recommends tesseract-ocr poppler-utils curl && rm -rf /var/lib/apt/lists/*
COPY requirements.txt requirements-lock.txt /app/
RUN pip install --no-cache-dir --extra-index-url https://download.pytorch.org/whl/cpu -r requirements-lock.txt
COPY student_part /app/student_part
WORKDIR /app/student_part
CMD ["python", "ingest/index.py", "--append"]
