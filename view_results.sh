#!/bin/bash

echo "DOCA Thesis Results Viewer"
echo "========================="

if [ ! -d "thesis-results" ]; then
    echo "No results directory found. Run tests first."
    exit 1
fi

cd thesis-results

echo "Available result files:"
ls -la *.csv *.txt 2>/dev/null || echo "No result files found"

echo ""
echo "Quick statistics preview:"

if [ -f "detailed_latency_results.csv" ]; then
    echo ""
    echo "Latency Results Preview:"
    echo "------------------------"
    head -3 detailed_latency_results.csv
    echo "..."
    echo "Total rows: $(wc -l < detailed_latency_results.csv)"
fi

if [ -f "scaling_performance_results.csv" ]; then
    echo ""
    echo "Scaling Results Preview:"
    echo "-----------------------"
    head -3 scaling_performance_results.csv
    echo "..."
    echo "Total rows: $(wc -l < scaling_performance_results.csv)"
fi

if [ -f "thesis_results_summary.txt" ]; then
    echo ""
    echo "Summary Report (first 20 lines):"
    echo "--------------------------------"
    head -20 thesis_results_summary.txt
fi

echo ""
echo "For detailed analysis, run: python3 ../statistical_analysis.py"
