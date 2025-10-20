#!/bin/bash
echo "=== Resource Utilization Analysis ==="

# Monitor resource usage during VF vs PF operations
kubectl top pods -n doca-system --containers
kubectl exec $(kubectl get pods -n doca-system -l app=doca-pipeline-vf-test -o jsonpath="{.items[0].metadata.name}") -n doca-system -- bash -c "
  echo 'Before VF operations:'
  cat /proc/meminfo | grep MemAvailable
  top -bn1 | grep 'Cpu(s)'
  
  # Run intensive VF operations
  for i in {1..100}; do
    doca_eth_txq_send_ethernet_frames -d mlx5_2 -m FF:FF:FF:FF:FF:FF -l 60 >/dev/null 2>&1
  done
  
  echo 'After VF operations:'
  cat /proc/meminfo | grep MemAvailable
  top -bn1 | grep 'Cpu(s)'
"
