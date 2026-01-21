# Use Python 3.11 slim image for smaller size
FROM python:3.11-slim

# Install ffmpeg (required for audio extraction)
RUN apt-get update && \
    apt-get install -y ffmpeg && \
    apt-get clean && \
    rm -rf /var/lib/apt/lists/*

# Set working directory
WORKDIR /app

# Copy requirements first for better caching
COPY requirements.txt .

# Install Python dependencies
RUN pip install --no-cache-dir -r requirements.txt

# Upgrade yt-dlp to latest version (critical for PO token support)
RUN pip install --upgrade --no-cache-dir yt-dlp

# Copy application files
COPY . .

# Create downloads directory
RUN mkdir -p downloads

# Expose port (Railway will set PORT env variable)
EXPOSE ${PORT:-5000}

# Run with gunicorn for production stability
CMD gunicorn --bind 0.0.0.0:${PORT:-5000} --workers 2 --threads 4 --timeout 300 app:app
