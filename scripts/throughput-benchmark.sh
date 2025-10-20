#!/bin/bash
echo "=== Throughput Analysis ==="

# Test maximum packets per second
kubectl exec $(kubectl get pods -n doca-system -l app=doca-pipeline-vf-test -o jsonpath="{.items[0].metadata.name}") -n doca-system -- bash -c "
  echo 'VF Maximum Throughput Test:'
  start=\$(date +%s)
  count=0
  timeout 30s bash -c 'while true; do
    doca_eth_txq_send_ethernet_frames -d mlx5_2 -m FF:FF:FF:FF:FF:FF -l 60 >/dev/null 2>&1
    ((count++))
  done' || true
  end=\$(date +%s)
  echo \"VF Throughput: \$count operations in 30 seconds = \$((count/30)) ops/sec\"
"
