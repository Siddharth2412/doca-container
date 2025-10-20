#!/bin/bash

echo "Testing Complete Compression Workflow"
echo "===================================="

# Create test data
mkdir -p data
cat > data/large-test.txt << 'TESTDATA'
This is a comprehensive test file for DOCA compression.
It contains multiple lines of text to provide better compression ratios.
The quick brown fox jumps over the lazy dog.
Lorem ipsum dolor sit amet, consectetur adipiscing elit.
Sed do eiusmod tempor incididunt ut labore et dolore magna aliqua.
Ut enim ad minim veniam, quis nostrud exercitation ullamco.
Laboris nisi ut aliquip ex ea commodo consequat.
TESTDATA

echo "Original file size:"
wc -c data/large-test.txt

echo ""
echo "1. Testing compression..."
podman run --rm --privileged \
    -v ~/doca-containers/data:/data:rw \
    doca-compress:latest \
    doca_compress_deflate -p 000c:01:00.0 -f /data/large-test.txt -o /data/compressed.dat -l 60

echo ""
echo "2. Testing decompression..."
podman run --rm --privileged \
    -v ~/doca-containers/data:/data:rw \
    doca-compress:latest \
    doca_decompress_deflate -p 000c:01:00.0 -f /data/compressed.dat -o /data/decompressed.txt -l 60

echo ""
echo "Results comparison:"
echo "Original size: $(wc -c < data/large-test.txt) bytes"
echo "Compressed size: $(wc -c < data/compressed.dat) bytes"
echo "Decompressed size: $(wc -c < data/decompressed.txt) bytes"

echo ""
echo "Content verification:"
if diff data/large-test.txt data/decompressed.txt > /dev/null; then
    echo "SUCCESS: Decompressed content matches original"
else
    echo "ERROR: Content mismatch"
fi

echo "Compression test completed!"
