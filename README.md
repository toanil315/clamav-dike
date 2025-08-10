# ClamAV DikeDataset Testing

This project builds a Docker-based ClamAV scanner and evaluates its detection accuracy against a subset of the DikeDataset, which contains both benign and malicious samples.
It runs entirely inside a network-isolated, restricted container to prevent accidental malware execution.

## How It Works

1. Build the Image (No Cache)

```bash
docker build --no-cache -t clamav-dike .
```

2. Run the Container in Safe Mode

```bash
docker run --rm \
  --network=none \
  --cap-drop=ALL \
  clamav-dike
```

--network=none → disables all network access (safe scanning). </br>
--cap-drop=ALL → removes Linux capabilities for extra security.

## What Happens Inside

1. ClamAV & dependencies are installed.
2. FreshClam updates the virus database.
3. A subset of DikeDataset is downloaded:

- 500 benign files
- 5,000 malicious files

4. A ground truth CSV is generated for evaluation.
5. ClamAV scans all files and writes results to scan.log.
6. A Node.js script (evaluate.js) compares ClamAV’s results with the ground truth and prints detection accuracy.

## Output

```bash
Total files: 5500
Correct malicious detections: 4036
Correct benign ignored: 499
Accuracy: 82.45%
```

## Why NOT Use the EICAR Test File Here

The EICAR test file is a harmless, standard anti-virus test pattern that all compliant scanners should detect as “malicious.”
However, in this project:

1. We need real-world detection performance — EICAR will always be detected, which skews accuracy results.
2. EICAR is synthetic — It doesn’t represent real malware complexity (packers, obfuscation, file types).
3. Our dataset already contains actual malicious samples — so EICAR adds no real value.
4. False sense of security — If ClamAV detects EICAR but fails real samples, the test would be misleading.

Instead, we use real malicious samples from DikeDataset in a network-isolated environment to ensure safe and realistic evaluation.

## Safety Warning

⚠ Never run this on your host system directly.
Even though the container is restricted:

- The malware files inside /app/samples are real.
- The only safe way to handle them is inside this isolated, read-only, network-disabled container.
