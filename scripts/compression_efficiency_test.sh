#!/bin/bash

echo "=== Compression Efficiency Analysis ==="
RESULTS_FILE="compression_efficiency_results.csv"
echo "Data_Type,Original_Size,Compressed_Size,Compression_Ratio,Processing_Time_Us" > $RESULTS_FILE

PF_POD=$(kubectl get pods -n doca-system -l app=doca-pipeline-enhanced -o jsonpath="{.items[0].metadata.name}")

if [ -z "$PF_POD" ]; then
    echo "Error: Enhanced pipeline pod not found"
    exit 1
fi

# Test different data types
declare -A data_types=(
    ["random"]="dd if=/dev/urandom of=/tmp/test_data.txt bs=10240 count=1 2>/dev/null"
    ["zeros"]="dd if=/dev/zero of=/tmp/test_data.txt bs=10240 count=1 2>/dev/null"
    ["text"]="for i in {1..100}; do echo 'This is a test line that should compress well when repeated many times' >> /tmp/test_data.txt; done"
    ["pattern"]="for i in {1..1024}; do echo 'ABCDEFGHIJ' >> /tmp/test_data.txt; done"
)

for data_type in "${!data_types[@]}"; do
    echo "Testing compression for: $data_type"
    
    for iteration in {1..5}; do
        result=$(kubectl exec $PF_POD -c compression-processor -n doca-system -- bash -c "
            # Generate test data
            rm -f /tmp/test_data.txt /tmp/compressed_data.dat
            ${data_types[$data_type]}
            
            original_size=$(echo $result | cut -d' ' -f1)
        compressed_size=$(echo $result | cut -d' ' -f2)
        ratio=$(echo $result | cut -d' ' -f3)
        processing_time=$(echo $result | cut -d' ' -f4)
        
        echo "${data_type}_${iteration},$original_size,$compressed_size,$ratio,$processing_time" >> $RESULTS_FILE
        echo "  $data_type iteration $iteration: ${original_size}B -> ${compressed_size}B (${ratio}%) in ${processing_time}μs"
    done
done

echo "Compression efficiency analysis saved to: $RESULTS_FILE"
