#!/bin/bash
set -e

# Navigate to project root
cd "$(dirname "$0")/.."

# Optional: Clean build folder
rm -rf build
mkdir -p build

# Create zip (manual packaging, mostly for inspection/testing)
zip -r build/lambda.zip lambda/*

echo "Lambda package created at build/lambda.zip"
