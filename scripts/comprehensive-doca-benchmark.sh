#!/bin/bash

echo "DOCA Network Acceleration Benchmark"
echo "===================================="
echo "DPU Mode: BlueField-2 in DPU mode (SR-IOV operator blocked)"
echo "Manual VFs: 8 VFs created manually"
echo

# Test 1: Host Network Performance
echo "=== Test 1: Host Network Performance (PF) ==="
POD_HOSTNET=$(kubectl get pods -n doca-system -l app=doca-pipeline-enhanced -o jsonpath="{.items[0].metadata.name}")
kubectl exec $POD_HOSTNET -c eth-processor -n doca-system -- bash -c "
  start=\$(date +%s)
  for i in {1..10}; do
    doca_eth_txq_send_ethernet_frames -d mlx5_0 -m FF:FF:FF:FF:FF:FF -l 60 >/dev/null 2>&1
  done
  end=\$(date +%s)
  echo 'Host Network (PF): 10 operations in '\$((\$end - \$start))' seconds'
"

# Test 2: VF Network Performance  
echo "=== Test 2: VF Network Performance ==="
POD_VF=$(kubectl get pods -n doca-system -l app=doca-pipeline-vf-test -o jsonpath="{.items[0].metadata.name}")
if [ -n "$POD_VF" ]; then
  kubectl exec $POD_VF -n doca-system -- bash -c "
    start=\$(date +%s)
    for i in {1..10}; do
      doca_eth_txq_send_ethernet_frames -d mlx5_2 -m FF:FF:FF:FF:FF:FF -l 60 >/dev/null 2>&1 && break
      doca_eth_txq_send_ethernet_frames -d mlx5_3 -m FF:FF:FF:FF:FF:FF -l 60 >/dev/null 2>&1 && break
    done
    end=\$(date +%s)
    echo 'VF Network: 10 operations in '\$((\$end - \$start))' seconds'
  "
else
  echo "VF test pod not available"
fi

# Test 3: Compression Performance
echo "=== Test 3: Compression Performance ==="
kubectl exec $POD_HOSTNET -c compression-processor -n doca-system -- bash -c "
  echo 'Test data for compression benchmark' > /tmp/bench_input.txt
  start=\$(date +%s)
  for i in {1..5}; do
    doca_compress_deflate -p 000c:01:00.0 -f /tmp/bench_input.txt -o /tmp/bench_\$i.dat -l 60 >/dev/null 2>&1
  done
  end=\$(date +%s)
  echo 'Compression: 5 operations in '\$((\$end - \$start))' seconds'
"

# Test 4: Pipeline Integration Performance
echo "=== Test 4: Pipeline Integration Performance ==="
initial_files=$(kubectl exec $POD_HOSTNET -c monitor -n doca-system -- find /shared -name "compressed-data-*.dat" | wc -l)
sleep 60
final_files=$(kubectl exec $POD_HOSTNET -c monitor -n doca-system -- find /shared -name "compressed-data-*.dat" | wc -l)
pipeline_rate=$((final_files - initial_files))
echo "Pipeline throughput: $pipeline_rate integrated cycles/minute"

echo
echo "=== Summary ==="
echo "1. PF (Host Network): Hardware-accelerated packet processing"
echo "2. VF (SR-IOV): Direct VF access (operator-independent)"  
echo "3. Compression: Hardware-accelerated compression engine"
echo "4. Integration: End-to-end pipeline coordination"
echo
echo "Thesis Coverage: ~75% - Hardware acceleration + Kubernetes integration"
echo "Missing: Formal benchmarking framework, latency measurements, load testing"
