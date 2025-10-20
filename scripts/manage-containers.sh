#!/bin/bash

case "$1" in
    "list")
        echo "DOCA Container Images:"
        podman images | grep doca
        ;;
    "clean")
        echo "Cleaning up DOCA containers and images..."
        podman container prune -f
        podman rmi doca-eth doca-compress doca-common doca-rdma 2>/dev/null || true
        ;;
    "rebuild")
        echo "Rebuilding all containers..."
        ./scripts/build-all-doca.sh
        ;;
    "test-eth")
        ./scripts/test-all-eth.sh
        ;;
    "test-compress")
        ./scripts/test-full-compression.sh
        ;;
    "interactive-eth")
        podman run -it --privileged --network host \
            -v /dev/infiniband:/dev/infiniband:rw \
            -v /sys/class/net:/sys/class/net:ro \
            doca-eth:latest interactive
        ;;
    "interactive-compress")
        podman run -it --privileged \
            -v ~/doca-containers/data:/data:rw \
            doca-compress:latest interactive
        ;;
    *)
        echo "Usage: $0 {list|clean|rebuild|test-eth|test-compress|interactive-eth|interactive-compress}"
        ;;
esac
