#!/bin/bash

echo "Validating Test Results"
echo "======================"

cd thesis-results 2>/dev/null || { echo "No results directory found. Run tests first."; exit 1; }

echo "Checking for result files..."
for file in *.csv *.txt; do
    if [ -f "$file" ]; then
        lines=$(wc -l < "$file")
        echo "  $file: $lines lines"
    fi
done

echo ""
echo "Data quality check:"

# Check if we have sufficient data points
if [ -f "detailed_latency_results.csv" ]; then
    vf_count=$(grep "VF," detailed_latency_results.csv | wc -l)
    pf_count=$(grep "PF," detailed_latency_results.csv | wc -l)
    echo "  Latency samples - VF: $vf_count, PF: $pf_count"
    
    if [ $vf_count -ge 30 ] && [ $pf_count -ge 30 ]; then
        echo "  ✓ Sufficient data for statistical significance"
    else
        echo "  ⚠ Consider more samples for better statistical power"
    fi
fi

echo ""
echo "Validation complete."
