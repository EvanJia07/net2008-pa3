# Start with Python 3.12
FROM python:3.12-slim-bookworm

# Set the working folder inside the container
WORKDIR /app

# Copy our Python program into the container
COPY logsum.py .

# Create a non-root user and prepare the output folder
RUN useradd --create-home appuser && \
    mkdir /out && \
    chown appuser:appuser /out

# Run as a normal user, not administrator
USER appuser

# Start the Python program and allow arguments
ENTRYPOINT ["python", "logsum.py"]