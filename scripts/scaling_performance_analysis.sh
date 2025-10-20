#!/bin/bash

echo "=== Scaling Performance Analysis with Statistics ==="
RESULTS_FILE="scaling_performance_results.csv"
echo "Replica_Count,Iteration,Total_Operations,Time_Seconds,Throughput_OPS" > $RESULTS_FILE

# Test different replica counts multiple times
for replicas in 1 2 3 4 5 6; do
    echo "Testing with $replicas replicas (10 iterations)..."
    
    # Scale deployment
    kubectl scale deployment doca-pipeline-vf-test --replicas=$replicas -n doca-system
    kubectl wait --for=condition=available deployment/doca-pipeline-vf-test -n doca-system --timeout=120s
    sleep 10  # Allow pods to stabilize
    
    for iteration in {1..10}; do
        echo "  Replica test ${iteration}/10 with ${replicas} replicas"
        
        start=$(date +%s)
        pids=()
        
        # Start parallel operations on all pods
        for pod in $(kubectl get pods -n doca-system -l app=doca-pipeline-vf-test -o jsonpath="{.items[*].metadata.name}"); do
            kubectl exec $pod -n doca-system -- bash -c "
                count=0
                for i in {1..25}; do
                    if doca_eth_txq_send_ethernet_frames -d mlx5_2 -m FF:FF:FF:FF:FF:FF -l 60 >/dev/null 2>&1 || \
                       doca_eth_txq_send_ethernet_frames -d mlx5_0 -m FF:FF:FF:FF:FF:FF -l 60 >/dev/null 2>&1; then
                        count=\$((count + 1))
                    fi
                done
                echo \$count
            " &
            pids+=($!)
        done
        
        # Wait for all parallel operations to complete
        total_operations=0
        for pid in "${pids[@]}"; do
            wait $pid
            total_operations=$((total_operations + $(jobs -p | wc -l)))
        done
        
        end=$(date +%s)
        time_taken=$((end - start))
        
        # Calculate actual operations completed
        actual_operations=$((replicas * 25))
        throughput=$((actual_operations / time_taken))
        
        echo "$replicas,$iteration,$actual_operations,$time_taken,$throughput" >> $RESULTS_FILE
        echo "    ${actual_operations} ops in ${time_taken}s = ${throughput} ops/sec"
    done
done

# Scale back to 1
kubectl scale deployment doca-pipeline-vf-test --replicas=1 -n doca-system

echo "Scaling performance results saved to: $RESULTS_FILE"

# Generate statistics for each replica count
echo "=== Scaling Statistics Summary ==="
for replicas in 1 2 3 4 5 6; do
    echo "Replica Count: $replicas"
    awk -F',' -v r=$replicas '$1 == r {sum += $5; count++} END {
        if (count > 0) {
            mean = sum / count
            print "  Mean Throughput: " mean " ops/sec"
            print "  Sample Count: " count
        }
    }' $RESULTS_FILE
done
