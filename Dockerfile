FROM ubuntu:22.04

# Install dependencies
RUN apt-get update && apt-get install -y \
    clamav clamav-daemon wget unzip nodejs npm git coreutils && \
    rm -rf /var/lib/apt/lists/*

# Update ClamAV database
RUN freshclam

# Create work directory
WORKDIR /app

# Download partial DikeDataset (only 500 benign, 2000 malware)
RUN git clone https://github.com/iosifache/DikeDataset.git /tmp/DikeDataset && \
    mkdir -p /app/samples/benign /app/samples/malware && \
    # list all files inside benign/malware folder get the first n items copy into benign/malware folder
    ls /tmp/DikeDataset/files/benign | head -n 500 | xargs -I{} cp /tmp/DikeDataset/files/benign/{} /app/samples/benign/ && \
    ls /tmp/DikeDataset/files/malware | head -n 5000 | xargs -I{} cp /tmp/DikeDataset/files/malware/{} /app/samples/malware/ && \
    rm -rf /tmp/DikeDataset

# Generate ground truth CSV
RUN ( \
  for f in /app/samples/benign/*; do echo "$(basename "$f"),benign"; done; \
  for f in /app/samples/malware/*; do echo "$(basename "$f"),malicious"; done \
) > /app/groundtruth.csv

# Combine benign and malware into one folder
RUN mkdir /app/samples/mixed && \
    cp /app/samples/benign/* /app/samples/mixed/ && \
    cp /app/samples/malware/* /app/samples/mixed/ && \
    find /app/samples/mixed -type f | shuf > /app/filelist.txt

# Copy evaluation script
COPY evaluate.js /app/evaluate.js

# Run ClamAV scan and evaluate
CMD clamscan -r /app/samples/mixed > /app/scan.log && node /app/evaluate.js
