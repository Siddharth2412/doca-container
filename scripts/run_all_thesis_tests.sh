#!/bin/bash

# DOCA Network Acceleration Thesis - Comprehensive Test Suite
# Author: Your Name
# Purpose: Statistical analysis of network acceleration performance

set -e

# Configuration
RESULTS_DIR="thesis-results"
NUM_ITERATIONS=10
TEST_DURATION=30

# Create results directory
mkdir -p "$RESULTS_DIR"

echo "========================================"
echo "DOCA Network Acceleration Test Suite"
echo "========================================"
echo "Results will be saved to: $RESULTS_DIR"
echo "Number of iterations: $NUM_ITERATIONS"
echo

# Function to calculate statistics
calculate_stats() {
    local data_file=$1
    local metric_name=$2
    
    if [ ! -f "$data_file" ] || [ ! -s "$data_file" ]; then
        echo "No data available for $metric_name"
        return
    fi
    
    echo "=== Statistical Analysis: $metric_name ==="
    
    # Read data into array
    local values=()
    while IFS= read -r line; do
        values+=($line)
    done < "$data_file"
    
    local count=${#values[@]}
    if [ $count -eq 0 ]; then
        echo "No valid data points"
        return
    fi
    
    # Calculate sum
    local sum=0
    for val in "${values[@]}"; do
        sum=$((sum + val))
    done
    
    # Calculate mean
    local mean=$((sum / count))
    
    # Calculate median (sort array first)
    IFS=$'\n' sorted=($(sort -n <<<"${values[*]}"))
    unset IFS
    
    local median
    if [ $((count % 2)) -eq 1 ]; then
        median=${sorted[$((count / 2))]}
    else
        local mid1=${sorted[$((count / 2 - 1))]}
        local mid2=${sorted[$((count / 2))]}
        median=$(((mid1 + mid2) / 2))
    fi
    
    # Calculate standard deviation
    local sum_sq_diff=0
    for val in "${values[@]}"; do
        local diff=$((val - mean))
        sum_sq_diff=$((sum_sq_diff + diff * diff))
    done
    
    local variance=$((sum_sq_diff / count))
    local std_dev=$(echo "sqrt($variance)" | bc -l)
    
    # Find min and max
    local min=${sorted[0]}
    local max=${sorted[$((count - 1))]}
    
    # Output results
    echo "Count: $count"
    echo "Mean: $mean"
    echo "Median: $median"
    echo "Standard Deviation: $(printf "%.2f" $std_dev)"
    echo "Min: $min"
    echo "Max: $max"
    echo "Range: $((max - min))"
    echo
    
    # Save to results file
    cat >> "$RESULTS_DIR/statistical_summary.txt" << EOF
$metric_name Statistics:
- Count: $count
- Mean: $mean
- Median: $median  
- Std Dev: $(printf "%.2f" $std_dev)
- Min: $min
- Max: $max
- Range: $((max - min))

EOF
}

# Test 1: VF Latency Testing (Repeated measurements)
echo "Test 1: VF Latency Analysis ($NUM_ITERATIONS iterations)"
echo "======================================================="

VF_POD=$(kubectl get pods -n doca-system -l app=doca-pipeline-vf-test -o jsonpath="{.items[0].metadata.name}")
if [ -z "$VF_POD" ]; then
    echo "Error: VF test pod not found"
    exit 1
fi

rm -f "$RESULTS_DIR/vf_latency.txt"
for i in $(seq 1 $NUM_ITERATIONS); do
    echo "VF Latency Test $i/$NUM_ITERATIONS"
    
    latency=$(kubectl exec $VF_POD -n doca-system -- bash -c "
        start=\$(date +%s%6N)
        doca_eth_txq_send_ethernet_frames -d mlx5_2 -m FF:FF:FF:FF:FF:FF -l 60 >/dev/null 2>&1 || \
        doca_eth_txq_send_ethernet_frames -d mlx5_0 -m FF:FF:FF:FF:FF:FF -l 60 >/dev/null 2>&1
        end=\$(date +%s%6N)
        echo \$((\$end - \$start))
    ")
    
    echo "$latency" >> "$RESULTS_DIR/vf_latency.txt"
    echo "  Latency: ${latency} microseconds"
    sleep 2
done

calculate_stats "$RESULTS_DIR/vf_latency.txt" "VF Latency (microseconds)"

# Test 2: PF Latency Testing (for comparison)
echo "Test 2: PF Latency Analysis ($NUM_ITERATIONS iterations)"
echo "======================================================"

PF_POD=$(kubectl get pods -n doca-system -l app=doca-pipeline-enhanced -o jsonpath="{.items[0].metadata.name}")
if [ -z "$PF_POD" ]; then
    echo "Warning: PF test pod not found, skipping PF comparison"
else
    rm -f "$RESULTS_DIR/pf_latency.txt"
    for i in $(seq 1 $NUM_ITERATIONS); do
        echo "PF Latency Test $i/$NUM_ITERATIONS"
        
        latency=$(kubectl exec $PF_POD -c eth-processor -n doca-system -- bash -c "
            start=\$(date +%s%6N)
            doca_eth_txq_send_ethernet_frames -d mlx5_0 -m FF:FF:FF:FF:FF:FF -l 60 >/dev/null 2>&1
            end=\$(date +%s%6N)
            echo \$((\$end - \$start))
        ")
        
        echo "$latency" >> "$RESULTS_DIR/pf_latency.txt"
        echo "  Latency: ${latency} microseconds"
        sleep 2
    done
    
    calculate_stats "$RESULTS_DIR/pf_latency.txt" "PF Latency (microseconds)"
fi

# Test 3: Throughput Testing (Repeated measurements)
echo "Test 3: Throughput Analysis ($NUM_ITERATIONS iterations)"
echo "======================================================="

rm -f "$RESULTS_DIR/throughput.txt"
for i in $(seq 1 $NUM_ITERATIONS); do
    echo "Throughput Test $i/$NUM_ITERATIONS"
    
    throughput=$(kubectl exec $VF_POD -n doca-system -- bash -c "
        count=0
        start=\$(date +%s)
        end_time=\$((\$(date +%s) + $TEST_DURATION))
        
        while [ \$(date +%s) -lt \$end_time ]; do
            if doca_eth_txq_send_ethernet_frames -d mlx5_2 -m FF:FF:FF:FF:FF:FF -l 60 >/dev/null 2>&1 || \
               doca_eth_txq_send_ethernet_frames -d mlx5_0 -m FF:FF:FF:FF:FF:FF -l 60 >/dev/null 2>&1; then
                count=\$((\$count + 1))
            fi
        done
        
        actual_time=\$((\$(date +%s) - \$start))
        echo \$((\$count / \$actual_time))
    ")
    
    echo "$throughput" >> "$RESULTS_DIR/throughput.txt"
    echo "  Throughput: ${throughput} ops/sec"
done

calculate_stats "$RESULTS_DIR/throughput.txt" "Throughput (ops/sec)"

# Test 4: Compression Performance Testing
echo "Test 4: Compression Performance Analysis ($NUM_ITERATIONS iterations)"
echo "=================================================================="

if [ -n "$PF_POD" ]; then
    # Test different data sizes
    for size in 1024 4096 16384 65536; do
        echo "Testing compression for ${size} byte files"
        rm -f "$RESULTS_DIR/compression_${size}.txt"
        
        for i in $(seq 1 $NUM_ITERATIONS); do
            echo "  Compression test ${i}/${NUM_ITERATIONS} for ${size} bytes"
            
            comp_time=$(kubectl exec $PF_POD -c compression-processor -n doca-system -- bash -c "
                dd if=/dev/urandom of=/tmp/test_${size}_${i}.dat bs=${size} count=1 2>/dev/null
                start=\$(date +%s%6N)
                doca_compress_deflate -p 000c:01:00.0 -f /tmp/test_${size}_${i}.dat -o /tmp/compressed_${size}_${i}.dat -l 60 >/dev/null 2>&1
                end=\$(date +%s%6N)
                echo \$((\$end - \$start))
                rm -f /tmp/test_${size}_${i}.dat /tmp/compressed_${size}_${i}.dat
            ")
            
            echo "$comp_time" >> "$RESULTS_DIR/compression_${size}.txt"
        done
        
        calculate_stats "$RESULTS_DIR/compression_${size}.txt" "Compression Time ${size}B (microseconds)"
    done
fi

# Test 5: Scaling Analysis (Multiple runs)
echo "Test 5: Scaling Analysis (Multiple replica configurations)"
echo "=========================================================="

for replicas in 1 2 3 5; do
    echo "Testing with $replicas replicas (${NUM_ITERATIONS} runs)"
    rm -f "$RESULTS_DIR/scaling_${replicas}.txt"
    
    for i in $(seq 1 $NUM_ITERATIONS); do
        echo "  Scaling test ${i}/${NUM_ITERATIONS} with ${replicas} replicas"
        
        # Scale deployment
        kubectl scale deployment doca-pipeline-vf-test --replicas=$replicas -n doca-system >/dev/null
        kubectl wait --for=condition=available deployment/doca-pipeline-vf-test -n doca-system --timeout=60s >/dev/null
        sleep 5  # Allow pods to stabilize
        
        # Run load test
        start=$(date +%s)
        for pod in $(kubectl get pods -n doca-system -l app=doca-pipeline-vf-test -o jsonpath="{.items[*].metadata.name}"); do
            kubectl exec $pod -n doca-system -- bash -c "
                for i in {1..20}; do
                    doca_eth_txq_send_ethernet_frames -d mlx5_2 -m FF:FF:FF:FF:FF:FF -l 60 >/dev/null 2>&1 || \
                    doca_eth_txq_send_ethernet_frames -d mlx5_0 -m FF:FF:FF:FF:FF:FF -l 60 >/dev/null 2>&1
                done" &
        done
        wait
        end=$(date +%s)
        
        total_ops=$((replicas * 20))
        time_taken=$((end - start))
        throughput=$((total_ops / time_taken))
        
        echo "$throughput" >> "$RESULTS_DIR/scaling_${replicas}.txt"
        echo "    Throughput: ${throughput} ops/sec"
    done
    
    calculate_stats "$RESULTS_DIR/scaling_${replicas}.txt" "Scaling ${replicas} Replicas (ops/sec)"
done

# Scale back to 1 replica
kubectl scale deployment doca-pipeline-vf-test --replicas=1 -n doca-system >/dev/null

# Test 6: Resource Utilization Analysis
echo "Test 6: Resource Utilization Analysis"
echo "====================================="

kubectl exec $VF_POD -n doca-system -- bash -c "
    echo 'System Resource Analysis:' > /tmp/resource_analysis.txt
    echo '=========================' >> /tmp/resource_analysis.txt
    echo >> /tmp/resource_analysis.txt
    
    echo 'Memory Information:' >> /tmp/resource_analysis.txt
    cat /proc/meminfo | grep -E 'MemTotal|MemFree|MemAvailable|Buffers|Cached' >> /tmp/resource_analysis.txt
    echo >> /tmp/resource_analysis.txt
    
    echo 'CPU Information:' >> /tmp/resource_analysis.txt
    cat /proc/cpuinfo | grep -E 'processor|model name|cpu cores' >> /tmp/resource_analysis.txt
    echo >> /tmp/resource_analysis.txt
    
    echo 'Load Average:' >> /tmp/resource_analysis.txt
    cat /proc/loadavg >> /tmp/resource_analysis.txt
    echo >> /tmp/resource_analysis.txt
    
    echo 'Network Interface Statistics:' >> /tmp/resource_analysis.txt
    cat /proc/net/dev | grep -E 'enP12|mlx5' >> /tmp/resource_analysis.txt
    
    cat /tmp/resource_analysis.txt
" > "$RESULTS_DIR/resource_utilization.txt"

# Generate comprehensive summary report
echo "Generating comprehensive summary report..."
cat > "$RESULTS_DIR/thesis_results_summary.txt" << EOF
DOCA Network Acceleration Thesis - Comprehensive Results Summary
===============================================================

Test Configuration:
- Number of iterations per test: $NUM_ITERATIONS
- Throughput test duration: $TEST_DURATION seconds
- Test environment: $(kubectl version --client --short 2>/dev/null | head -1)
- Test date: $(date)

EOF

cat "$RESULTS_DIR/statistical_summary.txt" >> "$RESULTS_DIR/thesis_results_summary.txt"

# Generate comparison analysis if both VF and PF data exist
if [ -f "$RESULTS_DIR/vf_latency.txt" ] && [ -f "$RESULTS_DIR/pf_latency.txt" ]; then
    echo "Generating VF vs PF comparison analysis..."
    
    vf_mean=$(awk '{sum+=$1} END {print sum/NR}' "$RESULTS_DIR/vf_latency.txt")
    pf_mean=$(awk '{sum+=$1} END {print sum/NR}' "$RESULTS_DIR/pf_latency.txt")
    
    improvement=$(echo "scale=2; ($pf_mean - $vf_mean) * 100 / $pf_mean" | bc -l)
    
    cat >> "$RESULTS_DIR/thesis_results_summary.txt" << EOF

Performance Comparison Analysis:
==============================
VF Mean Latency: $vf_mean microseconds
PF Mean Latency: $pf_mean microseconds
Performance Improvement: $improvement% (VF faster than PF)

EOF
fi

echo "========================================"
echo "All tests completed successfully!"
echo "========================================"
echo
echo "Results saved to: $RESULTS_DIR/"
echo "Key files:"
echo "  - thesis_results_summary.txt (comprehensive summary)"
echo "  - statistical_summary.txt (detailed statistics)"
echo "  - Individual test data files (*_latency.txt, throughput.txt, etc.)"
echo
echo "Next steps:"
echo "1. Review thesis_results_summary.txt for key findings"
echo "2. Use statistical data in your thesis analysis"
echo "3. Create graphs/charts from the raw data files"
echo
