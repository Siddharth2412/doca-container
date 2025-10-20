#!/bin/bash

echo "=== Throughput Stress Testing ==="
RESULTS_FILE="throughput_stress_results.csv"
echo "Test_Duration,Operations_Completed,Throughput_OPS,Success_Rate" > $RESULTS_FILE

VF_POD=$(kubectl get pods -n doca-system -l app=doca-pipeline-vf-test -o jsonpath="{.items[0].metadata.name}")

# Test different durations
for duration in 10 30 60 120 300; do
    echo "Testing throughput for ${duration} seconds..."
    
    result=$(kubectl exec $VF_POD -n doca-system -- bash -c "
        success_count=0
        total_attempts=0
        start=\$(date +%s)
        end_time=\$((\$(date +%s) + $duration))
        
        while [ \$(date +%s) -lt \$end_time ]; do
            for device in mlx5_2 mlx5_3 mlx5_0; do
                if doca_eth_txq_send_ethernet_frames -d \$device -m FF:FF:FF:FF:FF:FF -l 60 >/dev/null 2>&1; then
                    success_count=\$((\$success_count + 1))
                    break
                fi
                total_attempts=\$((\$total_attempts + 1))
            done
            total_attempts=\$((\$total_attempts + 1))
        done
        
        actual_duration=\$((\$(date +%s) - \$start))
        throughput=\$((\$success_count / \$actual_duration))
        success_rate=\$((\$success_count * 100 / \$total_attempts))
        
        echo \"\$actual_duration \$success_count \$throughput \$success_rate\"
    ")
    
    actual_duration=$(echo $result | cut -d' ' -f1)
    operations=$(echo $result | cut -d' ' -f2)
    throughput=$(echo $result | cut -d' ' -f3)
    success_rate=$(echo $result | cut -d' ' -f4)
    
    echo "$actual_duration,$operations,$throughput,$success_rate" >> $RESULTS_FILE
    echo "Duration: ${actual_duration}s, Operations: $operations, Throughput: ${throughput} ops/sec, Success: ${success_rate}%"
done

echo "Throughput stress test results saved to: $RESULTS_FILE"
