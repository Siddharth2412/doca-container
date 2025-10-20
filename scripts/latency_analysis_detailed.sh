#!/bin/bash

echo "=== Detailed Latency Analysis with Statistical Rigor ==="
RESULTS_FILE="detailed_latency_results.csv"
echo "Test_Type,Iteration,Latency_Microseconds,Device_Used" > $RESULTS_FILE

VF_POD=$(kubectl get pods -n doca-system -l app=doca-pipeline-vf-test -o jsonpath="{.items[0].metadata.name}")
PF_POD=$(kubectl get pods -n doca-system -l app=doca-pipeline-enhanced -o jsonpath="{.items[0].metadata.name}")

# VF Latency Testing (50 iterations for statistical significance)
echo "Testing VF latency (50 iterations)..."
for i in {1..50}; do
    result=$(kubectl exec $VF_POD -n doca-system -- bash -c '
        for device in mlx5_2 mlx5_3 mlx5_0; do
            start=$(date +%s%6N)
            if doca_eth_txq_send_ethernet_frames -d $device -m FF:FF:FF:FF:FF:FF -l 60 >/dev/null 2>&1; then
                end=$(date +%s%6N)
                echo "$device $((end - start))"
                break
            fi
        done
    ')
    device=$(echo $result | cut -d' ' -f1)
    latency=$(echo $result | cut -d' ' -f2)
    echo "VF,$i,$latency,$device" >> $RESULTS_FILE
    echo "VF Test $i/50: $latency μs ($device)"
done

# PF Latency Testing (50 iterations)
if [ -n "$PF_POD" ]; then
    echo "Testing PF latency (50 iterations)..."
    for i in {1..50}; do
        latency=$(kubectl exec $PF_POD -c eth-processor -n doca-system -- bash -c '
            start=$(date +%s%6N)
            doca_eth_txq_send_ethernet_frames -d mlx5_0 -m FF:FF:FF:FF:FF:FF -l 60 >/dev/null 2>&1
            end=$(date +%s%6N)
            echo $((end - start))
        ')
        echo "PF,$i,$latency,mlx5_0" >> $RESULTS_FILE
        echo "PF Test $i/50: $latency μs"
    done
fi

# Statistical Analysis
echo "=== Statistical Analysis ==="
python3 << 'PYTHON'
import pandas as pd
import numpy as np
from scipy import stats

# Read data
df = pd.read_csv('detailed_latency_results.csv')

# Analyze VF data
vf_data = df[df['Test_Type'] == 'VF']['Latency_Microseconds']
pf_data = df[df['Test_Type'] == 'PF']['Latency_Microseconds'] if 'PF' in df['Test_Type'].values else []

print("VF Latency Statistics:")
print(f"Count: {len(vf_data)}")
print(f"Mean: {vf_data.mean():.2f} μs")
print(f"Median: {vf_data.median():.2f} μs")
print(f"Std Dev: {vf_data.std():.2f} μs")
print(f"95% Confidence Interval: {stats.t.interval(0.95, len(vf_data)-1, vf_data.mean(), stats.sem(vf_data))}")

if len(pf_data) > 0:
    print("\nPF Latency Statistics:")
    print(f"Count: {len(pf_data)}")
    print(f"Mean: {pf_data.mean():.2f} μs")
    print(f"Median: {pf_data.median():.2f} μs")
    print(f"Std Dev: {pf_data.std():.2f} μs")
    print(f"95% Confidence Interval: {stats.t.interval(0.95, len(pf_data)-1, pf_data.mean(), stats.sem(pf_data))}")
    
    # Statistical significance test
    t_stat, p_value = stats.ttest_ind(vf_data, pf_data)
    print(f"\nStatistical Significance Test:")
    print(f"t-statistic: {t_stat:.4f}")
    print(f"p-value: {p_value:.6f}")
    print(f"Significant difference: {'Yes' if p_value < 0.05 else 'No'}")
    
    improvement = (pf_data.mean() - vf_data.mean()) / pf_data.mean() * 100
    print(f"Performance improvement: {improvement:.2f}%")

PYTHON

echo "Results saved to: $RESULTS_FILE"
