# Usage

```bash
docker build -t clamav-dike .
docker run \
  --network=none \
  --cap-drop=ALL \
  clamav-dike
```

# Result

```bash
Total files: 5500
Correct malicious detections: 4036
Correct benign ignored: 499
Accuracy: 82.45%
```
