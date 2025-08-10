const fs = require("fs");

// Load ground truth
const groundTruth = {};
fs.readFileSync("./app/groundtruth.csv", "utf8")
  .trim()
  .split("\n")
  .forEach((line) => {
    const [file, label] = line.split(",");
    groundTruth[file] = label;
  });

// Parse ClamAV log
const log = fs.readFileSync("./app/scan.log", "utf8");
const detections = new Set();

log.split("\n").forEach((line) => {
  const match = line.match(/([^\/]+): (.+) FOUND/);
  if (match) {
    detections.add(match[1]);
  }
});

// Evaluate
let correct = 0;
let total = Object.keys(groundTruth).length;
let maliciousCorrect = 0;
let benignCorrect = 0;

for (const [file, label] of Object.entries(groundTruth)) {
  const detected = detections.has(file);
  if (label === "malicious") {
    if (detected) maliciousCorrect++;
  } else {
    if (!detected) benignCorrect++;
  }
}

correct = maliciousCorrect + benignCorrect;

console.log(`Total files: ${total}`);
console.log(`Correct malicious detections: ${maliciousCorrect}`);
console.log(`Correct benign ignored: ${benignCorrect}`);
console.log(`Accuracy: ${((correct / total) * 100).toFixed(2)}%`);
