#!/bin/bash
echo "=== Throughput Analysis (Fixed) ==="

kubectl exec $(kubectl get pods -n doca-system -l app=doca-pipeline-vf-test -o jsonpath="{.items[0].metadata.name}") -n doca-system -- bash -c "
  echo 'VF Maximum Throughput Test:'
  count=0
  start=\$(date +%s)
  
  # Run for exactly 30 seconds using a different approach
  end_time=\$((\$(date +%s) + 30))
  while [ \$(date +%s) -lt \$end_time ]; do
    if doca_eth_txq_send_ethernet_frames -d mlx5_2 -m FF:FF:FF:FF:FF:FF -l 60 >/dev/null 2>&1; then
      count=\$((\$count + 1))
    fi
  done
  
  actual_time=\$((\$(date +%s) - \$start))
  echo \"VF Throughput: \$count operations in \$actual_time seconds = \$((\$count/\$actual_time)) ops/sec\"
"
