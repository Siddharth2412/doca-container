#!/bin/bash

echo "=== Load Testing Analysis ==="

# Scale up the VF pipeline
kubectl scale deployment doca-pipeline-vf-test --replicas=3 -n doca-system
kubectl wait --for=condition=available deployment/doca-pipeline-vf-test -n doca-system --timeout=120s

# Measure parallel VF performance
echo "Testing 3x parallel VF processing..."
start=$(date +%s)
for pod in $(kubectl get pods -n doca-system -l app=doca-pipeline-vf-test -o jsonpath="{.items[*].metadata.name}"); do
  kubectl exec $pod -n doca-system -- bash -c "
    for i in {1..20}; do
      doca_eth_txq_send_ethernet_frames -d mlx5_2 -m FF:FF:FF:FF:FF:FF -l 60 >/dev/null 2>&1
    done" &
done
wait
end=$(date +%s)
echo "Parallel VF load test: 60 operations across 3 pods in $((end - start)) seconds"

# Scale back down
kubectl scale deployment doca-pipeline-vf-test --replicas=1 -n doca-system
