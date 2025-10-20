#!/bin/bash

echo "Testing All DOCA ETH Capabilities"
echo "================================="

echo "1. Testing single packet send..."
podman run --rm --privileged --network host \
    -v /dev/infiniband:/dev/infiniband:rw \
    -v /sys/class/net:/sys/class/net:ro \
    doca-eth:latest \
    doca_eth_txq_send_ethernet_frames -d mlx5_0 -m FF:FF:FF:FF:FF:FF -l 60

echo ""
echo "2. Testing batch packet send..."
podman run --rm --privileged --network host \
    -v /dev/infiniband:/dev/infiniband:rw \
    -v /sys/class/net:/sys/class/net:ro \
    doca-eth:latest \
    doca_eth_txq_batch_send_ethernet_frames -d mlx5_0 -l 60

echo ""
echo "3. Testing LSO packet send..."
podman run --rm --privileged --network host \
    -v /dev/infiniband:/dev/infiniband:rw \
    -v /sys/class/net:/sys/class/net:ro \
    doca-eth:latest \
    doca_eth_txq_lso_send_ethernet_frames -d mlx5_0 -l 60

echo "ETH tests completed!"
