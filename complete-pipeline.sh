#!/bin/bash

echo "Complete DOCA Build and Container Pipeline"
echo "=========================================="

# Step 1: Build all DOCA applications
echo "Step 1: Building all DOCA applications from source..."

cd /opt/mellanox/doca/samples

# Clean previous builds
rm -rf /tmp/build_*

# Build everything
echo "Building ETH samples..."
cd doca_eth/eth_txq_send_ethernet_frames && meson /tmp/build_eth && ninja -C /tmp/build_eth
cd ../eth_txq_batch_send_ethernet_frames && meson /tmp/build_eth_batch && ninja -C /tmp/build_eth_batch  
cd ../eth_txq_lso_send_ethernet_frames && meson /tmp/build_eth_lso && ninja -C /tmp/build_eth_lso

echo "Building compression samples..."
cd ../../doca_compress/compress_deflate && meson /tmp/build_compress && ninja -C /tmp/build_compress
cd ../decompress_deflate && meson /tmp/build_decompress && ninja -C /tmp/build_decompress

echo "Building common samples..."
cd ../../doca_common/pe_polling && meson /tmp/build_common && ninja -C /tmp/build_common

# Step 2: Set up container environment
echo "Step 2: Setting up container environment..."
cd ~/doca-containers

# Copy fresh binaries
echo "Copying fresh binaries..."
cp /tmp/build_eth/doca_eth_txq_send_ethernet_frames binaries/
cp /tmp/build_eth_batch/doca_eth_txq_batch_send_ethernet_frames binaries/
cp /tmp/build_eth_lso/doca_eth_txq_lso_send_ethernet_frames binaries/
cp /tmp/build_compress/doca_compress_deflate binaries/
cp /tmp/build_decompress/doca_decompress_deflate binaries/
cp /tmp/build_common/doca_pe_polling binaries/

# Step 3: Build containers
echo "Step 3: Building all containers..."
./scripts/build-all-doca.sh

# Step 4: Run tests
echo "Step 4: Running comprehensive tests..."
./scripts/test-all-eth.sh
echo ""
./scripts/test-full-compression.sh

echo ""
echo "Pipeline completed successfully!"
echo ""
echo "Available containers:"
podman images | grep doca
echo ""
echo "Manual usage examples:"
echo "Interactive ETH: podman run -it --privileged --network host -v /dev/infiniband:/dev/infiniband:rw doca-eth:latest interactive"
echo "Compression: podman run --privileged -v ~/doca-containers/data:/data:rw doca-compress:latest doca_compress_deflate -p 000c:01:00.0 -f /data/input.txt -o /data/output.dat -l 60"
