#!/bin/bash

echo "Quick DOCA Performance Test"
echo "==========================="

# Quick verification that pods are running
echo "Checking pod status..."
kubectl get pods -n doca-system | grep -E "(vf-test|enhanced)"

echo ""
echo "Running basic performance test..."

VF_POD=$(kubectl get pods -n doca-system -l app=doca-pipeline-vf-test -o jsonpath="{.items[0].metadata.name}")
if [ -n "$VF_POD" ]; then
    echo "Testing VF latency (5 samples)..."
    for i in {1..5}; do
        latency=$(kubectl exec $VF_POD -n doca-system -- bash -c "
            start=\$(date +%s%6N)
            doca_eth_txq_send_ethernet_frames -d mlx5_2 -m FF:FF:FF:FF:FF:FF -l 60 >/dev/null 2>&1 || \
            doca_eth_txq_send_ethernet_frames -d mlx5_0 -m FF:FF:FF:FF:FF:FF -l 60 >/dev/null 2>&1
            end=\$(date +%s%6N)
            echo \$((\$end - \$start))
        ")
        echo "  Sample $i: ${latency} microseconds"
    done
else
    echo "VF test pod not found"
fi

echo "Quick test completed. Run './scripts/run_all_thesis_tests.sh' for comprehensive analysis."
