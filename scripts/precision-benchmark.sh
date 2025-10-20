#!/bin/bash

echo "=== Precision Performance Analysis ==="

# Microsecond precision timing
kubectl exec $(kubectl get pods -n doca-system -l app=doca-pipeline-vf-test -o jsonpath="{.items[0].metadata.name}") -n doca-system -- bash -c "
  echo 'VF Latency Test (microsecond precision):'
  for i in {1..5}; do
    start=\$(date +%s%6N)
    doca_eth_txq_send_ethernet_frames -d mlx5_2 -m FF:FF:FF:FF:FF:FF -l 60 >/dev/null 2>&1
    end=\$(date +%s%6N)
    echo 'VF Operation \$i: '\$((\$end - \$start))' microseconds'
  done
"

kubectl exec $(kubectl get pods -n doca-system -l app=doca-pipeline-enhanced -o jsonpath="{.items[0].metadata.name}") -c eth-processor -n doca-system -- bash -c "
  echo 'PF Latency Test (microsecond precision):'
  for i in {1..5}; do
    start=\$(date +%s%6N)
    doca_eth_txq_send_ethernet_frames -d mlx5_0 -m FF:FF:FF:FF:FF:FF -l 60 >/dev/null 2>&1
    end=\$(date +%s%6N)
    echo 'PF Operation \$i: '\$((\$end - \$start))' microseconds'
  done
"
