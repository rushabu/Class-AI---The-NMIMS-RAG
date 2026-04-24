FROM python:3.11-slim

# Set working directory
WORKDIR /app

# Install system dependencies
RUN apt-get update && apt-get install -y \
    curl \
    && rm -rf /var/lib/apt/lists/*

# Copy requirements file
COPY requirements.txt /app/

# Install Python dependencies
RUN pip install --no-cache-dir --upgrade pip && \
    pip install --no-cache-dir -r requirements.txt

# Copy student_part code
COPY student_part /app/student_part

# Set working directory to student_part
WORKDIR /app/student_part

# Create necessary directories
RUN mkdir -p data/syllabus data/question_papers

# Default command (can be overridden)
CMD ["python", "ingest/index.py"]
