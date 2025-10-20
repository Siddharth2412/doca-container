#!/bin/bash

echo "=== Network Interface Performance Comparison ==="
RESULTS_FILE="interface_comparison_results.csv"
echo "Interface_Type,Interface_Name,Iteration,Latency_Microseconds,Success" > $RESULTS_FILE

VF_POD=$(kubectl get pods -n doca-system -l app=doca-pipeline-vf-test -o jsonpath="{.items[0].metadata.name}")

# Get available interfaces
interfaces=$(kubectl exec $VF_POD -n doca-system -- bash -c '
    echo "Available interfaces for testing:"
    # Check for mlx5 devices
    for device in mlx5_0 mlx5_1 mlx5_2 mlx5_3; do
        if doca_eth_txq_send_ethernet_frames -d $device -m FF:FF:FF:FF:FF:FF -l 60 >/dev/null 2>&1; then
            echo "DOCA_DEVICE:$device"
        fi
    done
')

echo "$interfaces"

# Test each available interface
echo "$interfaces" | grep "DOCA_DEVICE:" | while IFS=':' read -r prefix interface; do
    echo "Testing interface: $interface"
    
    for iteration in {1..20}; do
        result=$(kubectl exec $VF_POD -n doca-system -- bash -c "
            start=\$(date +%s%6N)
            if doca_eth_txq_send_ethernet_frames -d $interface -m FF:FF:FF:FF:FF:FF -l 60 >/dev/null 2>&1; then
                end=\$(date +%s%6N)
                latency=\$((\$end - \$start))
                echo \"\$latency SUCCESS\"
            else
                echo \"0 FAILED\"
            fi
        ")
        
        latency=$(echo $result | cut -d' ' -f1)
        success=$(echo $result | cut -d' ' -f2)
        
        # Determine interface type
        if [[ $interface == *"_0" ]]; then
            interface_type="PF"
        else
            interface_type="VF"
        fi
        
        echo "$interface_type,$interface,$iteration,$latency,$success" >> $RESULTS_FILE
        echo "  $interface iteration $iteration: $latency μs ($success)"
    done
done

echo "Interface comparison results saved to: $RESULTS_FILE"
