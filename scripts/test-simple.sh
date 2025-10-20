#!/bin/bash

echo "Testing DOCA Containers"
echo "======================="

# Test ETH
echo "1. Testing ETH container..."
podman run --rm --privileged --network host \
    -v /dev/infiniband:/dev/infiniband:rw \
    doca-eth:latest \
    doca_eth_txq_send_ethernet_frames -d mlx5_0 -m FF:FF:FF:FF:FF:FF -l 60

# Test compression  
echo "2. Testing compression..."
mkdir -p data
echo "Test compression data" > data/test.txt
podman run --rm --privileged \
    -v ~/doca-containers/data:/data:rw \
    doca-compress:latest \
    doca_compress_deflate -p 000c:01:00.0 -f /data/test.txt -o /data/compressed.dat -l 60

# Test common
echo "3. Testing common..."
podman run --rm --privileged \
    doca-common:latest \
    doca_pe_polling

echo "All tests completed!"
