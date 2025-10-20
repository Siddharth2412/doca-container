#!/bin/bash
echo "=== Scaling Analysis ==="

for replicas in 1 2 3 5; do
  echo "Testing with $replicas replicas..."
  kubectl scale deployment doca-pipeline-vf-test --replicas=$replicas -n doca-system
  kubectl wait --for=condition=available deployment/doca-pipeline-vf-test -n doca-system --timeout=120s
  
  # Measure aggregate performance
  start=$(date +%s)
  for pod in $(kubectl get pods -n doca-system -l app=doca-pipeline-vf-test -o jsonpath="{.items[*].metadata.name}"); do
    kubectl exec $pod -n doca-system -- bash -c "
      for i in {1..50}; do
        doca_eth_txq_send_ethernet_frames -d mlx5_2 -m FF:FF:FF:FF:FF:FF -l 60 >/dev/null 2>&1
      done" &
  done
  wait
  end=$(date +%s)
  
  total_ops=$((replicas * 50))
  echo "Replicas: $replicas, Operations: $total_ops, Time: $((end - start))s, Throughput: $((total_ops / (end - start))) ops/sec"
done

kubectl scale deployment doca-pipeline-vf-test --replicas=1 -n doca-system
