#!/bin/bash

echo "=== Resource Impact Analysis ==="
RESULTS_FILE="resource_impact_results.csv"
echo "Phase,Memory_Available_MB,CPU_Usage_Percent,Load_1min,Load_5min,Load_15min" > $RESULTS_FILE

VF_POD=$(kubectl get pods -n doca-system -l app=doca-pipeline-vf-test -o jsonpath="{.items[0].metadata.name}")

# Baseline measurement
echo "Recording baseline resource usage..."
baseline=$(kubectl exec $VF_POD -n doca-system -- bash -c '
    mem_avail=$(grep MemAvailable /proc/meminfo | awk "{print \$2/1024}")
    cpu_usage=$(top -bn1 | grep "Cpu(s)" | awk "{print \$2}" | sed "s/%us,//")
    load_avg=$(cat /proc/loadavg | awk "{print \$1 \",\" \$2 \",\" \$3}")
    echo "$mem_avail,$cpu_usage,$load_avg"
')
echo "Baseline,$baseline" >> $RESULTS_FILE

# During light load
echo "Recording resource usage during light load..."
kubectl exec $VF_POD -n doca-system -- bash -c '
    # Light load: 10 operations
    for i in {1..10}; do
        doca_eth_txq_send_ethernet_frames -d mlx5_2 -m FF:FF:FF:FF:FF:FF -l 60 >/dev/null 2>&1 || \
        doca_eth_txq_send_ethernet_frames -d mlx5_0 -m FF:FF:FF:FF:FF:FF -l 60 >/dev/null 2>&1
    done
' &

sleep 5
light_load=$(kubectl exec $VF_POD -n doca-system -- bash -c '
    mem_avail=$(grep MemAvailable /proc/meminfo | awk "{print \$2/1024}")
    cpu_usage=$(top -bn1 | grep "Cpu(s)" | awk "{print \$2}" | sed "s/%us,//")
    load_avg=$(cat /proc/loadavg | awk "{print \$1 \",\" \$2 \",\" \$3}")
    echo "$mem_avail,$cpu_usage,$load_avg"
')
echo "Light_Load,$light_load" >> $RESULTS_FILE
wait

# During heavy load
echo "Recording resource usage during heavy load..."
kubectl exec $VF_POD -n doca-system -- bash -c '
    # Heavy load: continuous for 30 seconds
    end_time=$(($(/bin/date +%s) + 30))
    while [ $(/bin/date +%s) -lt $end_time ]; do
        doca_eth_txq_send_ethernet_frames -d mlx5_2 -m FF:FF:FF:FF:FF:FF -l 60 >/dev/null 2>&1 || \
        doca_eth_txq_send_ethernet_frames -d mlx5_0 -m FF:FF:FF:FF:FF:FF -l 60 >/dev/null 2>&1
    done
' &

sleep 15
heavy_load=$(kubectl exec $VF_POD -n doca-system -- bash -c '
    mem_avail=$(grep MemAvailable /proc/meminfo | awk "{print \$2/1024}")
    cpu_usage=$(top -bn1 | grep "Cpu(s)" | awk "{print \$2}" | sed "s/%us,//")
    load_avg=$(cat /proc/loadavg | awk "{print \$1 \",\" \$2 \",\" \$3}")
    echo "$mem_avail,$cpu_usage,$load_avg"
')
echo "Heavy_Load,$heavy_load" >> $RESULTS_FILE
wait

# Recovery measurement
echo "Recording resource usage after load (recovery)..."
sleep 10
recovery=$(kubectl exec $VF_POD -n doca-system -- bash -c '
    mem_avail=$(grep MemAvailable /proc/meminfo | awk "{print \$2/1024}")
    cpu_usage=$(top -bn1 | grep "Cpu(s)" | awk "{print \$2}" | sed "s/%us,//")
    load_avg=$(cat /proc/loadavg | awk "{print \$1 \",\" \$2 \",\" \$3}")
    echo "$mem_avail,$cpu_usage,$load_avg"
')
echo "Recovery,$recovery" >> $RESULTS_FILE

echo "Resource impact analysis saved to: $RESULTS_FILE"
