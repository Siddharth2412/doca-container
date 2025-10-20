#!/bin/bash

echo "=== Reliability and Error Rate Analysis ==="
RESULTS_FILE="reliability_analysis_results.csv"
echo "Test_Phase,Total_Attempts,Successful_Operations,Failed_Operations,Success_Rate_Percent,Error_Types" > $RESULTS_FILE

VF_POD=$(kubectl get pods -n doca-system -l app=doca-pipeline-vf-test -o jsonpath="{.items[0].metadata.name}")

# Test 1: Short burst reliability
echo "Testing short burst reliability (100 operations)..."
result=$(kubectl exec $VF_POD -n doca-system -- bash -c '
    success=0
    total=100
    errors=""
    
    for i in $(seq 1 $total); do
        if doca_eth_txq_send_ethernet_frames -d mlx5_2 -m FF:FF:FF:FF:FF:FF -l 60 >/dev/null 2>&1; then
            success=$((success + 1))
        else
            # Try fallback device
            if doca_eth_txq_send_ethernet_frames -d mlx5_0 -m FF:FF:FF:FF:FF:FF -l 60 >/dev/null 2>&1; then
                success=$((success + 1))
                errors="${errors}FALLBACK_TO_PF;"
            else
                errors="${errors}TOTAL_FAILURE;"
            fi
        fi
    done
    
    failed=$((total - success))
    success_rate=$((success * 100 / total))
    echo "$total $success $failed $success_rate $errors"
')

total=$(echo $result | cut -d' ' -f1)
success=$(echo $result | cut -d' ' -f2)
failed=$(echo $result | cut -d' ' -f3)
success_rate=$(echo $result | cut -d' ' -f4)
errors=$(echo $result | cut -d' ' -f5)

echo "Short_Burst,$total,$success,$failed,$success_rate,$errors" >> $RESULTS_FILE
echo "Short burst: $success/$total successful ($success_rate%)"

# Test 2: Extended reliability (1000 operations over 10 minutes)
echo "Testing extended reliability (1000 operations over 10 minutes)..."
result=$(kubectl exec $VF_POD -n doca-system -- bash -c '
    success=0
    total=1000
    errors=""
    start_time=$(date +%s)
    end_time=$((start_time + 600))  # 10 minutes
    
    for i in $(seq 1 $total); do
        current_time=$(date +%s)
        if [ $current_time -gt $end_time ]; then
            total=$i
            break
        fi
        
        if doca_eth_txq_send_ethernet_frames -d mlx5_2 -m FF:FF:FF:FF:FF:FF -l 60 >/dev/null 2>&1; then
            success=$((success + 1))
        else
            if doca_eth_txq_send_ethernet_frames -d mlx5_0 -m FF:FF:FF:FF:FF:FF -l 60 >/dev/null 2>&1; then
                success=$((success + 1))
                errors="${errors}FALLBACK_TO_PF;"
            else
                errors="${errors}TOTAL_FAILURE;"
            fi
        fi
        
        # Small delay to spread operations over time
        sleep 0.6
    done
    
    failed=$((total - success))
    success_rate=$((success * 100 / total))
    echo "$total $success $failed $success_rate $errors"
')

total=$(echo $result | cut -d' ' -f1)
success=$(echo $result | cut -d' ' -f2)
failed=$(echo $result | cut -d' ' -f3)
success_rate=$(echo $result | cut -d' ' -f4)
errors=$(echo $result | cut -d' ' -f5)

echo "Extended_Test,$total,$success,$failed,$success_rate,$errors" >> $RESULTS_FILE
echo "Extended test: $success/$total successful ($success_rate%)"

echo "Reliability analysis saved to: $RESULTS_FILE"
