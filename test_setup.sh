#!/bin/bash

# DOCA Thesis Test Environment Setup Script
# This script sets up all the testing infrastructure

echo "Setting up DOCA Thesis Test Environment"
echo "========================================"

# Create necessary directories
mkdir -p scripts
mkdir -p thesis-results

# Make all scripts executable
echo "Making scripts executable..."
chmod +x scripts/*.sh 2>/dev/null || true

# Install required dependencies in the system
echo "Checking system dependencies..."

# Check if bc is available (needed for calculations)
if ! command -v bc &> /dev/null; then
    echo "Installing bc calculator..."
    apt update && apt install -y bc
fi

# Check if Python3 is available
if ! command -v python3 &> /dev/null; then
    echo "Python3 not found. Installing..."
    apt update && apt install -y python3 python3-pip
fi

# Install required Python packages
echo "Installing Python packages for statistical analysis..."
pip3 install pandas numpy scipy matplotlib seaborn 2>/dev/null || echo "Note: Python packages installation failed. Install manually if needed."

# Create a simple test runner script
cat > run_quick_test.sh << 'EOF'
#!/bin/bash

echo "Quick DOCA Performance Test"
echo "==========================="

# Quick verification that pods are running
echo "Checking pod status..."
kubectl get pods -n doca-system | grep -E "(vf-test|enhanced)"

echo ""
echo "Running basic performance test..."

VF_POD=$(kubectl get pods -n doca-system -l app=doca-pipeline-vf-test -o jsonpath="{.items[0].metadata.name}")
if [ -n "$VF_POD" ]; then
    echo "Testing VF latency (5 samples)..."
    for i in {1..5}; do
        latency=$(kubectl exec $VF_POD -n doca-system -- bash -c "
            start=\$(date +%s%6N)
            doca_eth_txq_send_ethernet_frames -d mlx5_2 -m FF:FF:FF:FF:FF:FF -l 60 >/dev/null 2>&1 || \
            doca_eth_txq_send_ethernet_frames -d mlx5_0 -m FF:FF:FF:FF:FF:FF -l 60 >/dev/null 2>&1
            end=\$(date +%s%6N)
            echo \$((\$end - \$start))
        ")
        echo "  Sample $i: ${latency} microseconds"
    done
else
    echo "VF test pod not found"
fi

echo "Quick test completed. Run './scripts/run_all_thesis_tests.sh' for comprehensive analysis."
EOF

chmod +x run_quick_test.sh

# Create a data validation script
cat > validate_results.sh << 'EOF'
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
EOF

chmod +x validate_results.sh

# Create requirements file for Python dependencies
cat > requirements.txt << 'EOF'
pandas>=1.3.0
numpy>=1.20.0
scipy>=1.7.0
matplotlib>=3.3.0
seaborn>=0.11.0
EOF

# Create a comprehensive README
cat > README_TESTS.md << 'EOF'
# DOCA Network Acceleration Thesis - Testing Suite

## Quick Start

1. **Run Quick Test** (2-3 minutes):
   ```bash
   ./run_quick_test.sh
   ```

2. **Run Comprehensive Tests** (2-3 hours):
   ```bash
   ./scripts/run_all_thesis_tests.sh
   ```

3. **Analyze Results**:
   ```bash
   cd thesis-results
   python3 ../statistical_analysis.py
   ```

## Test Scripts Overview

### Core Scripts
- `comprehensive_test_suite.sh` - Main statistical testing framework
- `latency_analysis_detailed.sh` - Detailed latency with confidence intervals
- `throughput_stress_test.sh` - Sustained throughput analysis
- `scaling_performance_analysis.sh` - Horizontal scaling evaluation

### Specialized Scripts
- `resource_impact_analysis.sh` - CPU/Memory utilization
- `compression_efficiency_test.sh` - Compression ratio analysis
- `reliability_analysis.sh` - Error rate and reliability testing
- `network_interface_comparison.sh` - VF vs PF comparison

## Output Files

### Statistical Data Files
- `detailed_latency_results.csv` - Raw latency measurements with device info
- `throughput_stress_results.csv` - Sustained throughput data
- `scaling_performance_results.csv` - Horizontal scaling measurements
- `compression_efficiency_results.csv` - Compression ratios and timing
- `reliability_analysis_results.csv` - Error rates and success ratios

### Analysis Reports
- `thesis_results_summary.txt` - Comprehensive summary for thesis
- `statistical_summary.txt` - Detailed statistics with confidence intervals

## Statistical Significance Requirements

For thesis-quality results, ensure:
- **Latency tests**: Minimum 30 samples per condition
- **Throughput tests**: Multiple duration tests (10s, 30s, 60s+)
- **Scaling tests**: 10+ iterations per replica count
- **Confidence level**: 95% (α = 0.05)
- **Effect size**: Report Cohen's d values

## Data Analysis

The Python analysis script provides:
- Mean, median, standard deviation
- 95% confidence intervals
- Statistical significance testing (t-tests)
- Effect size calculations (Cohen's d)
- Performance improvement percentages

## Troubleshooting

### Pod Not Found Errors
```bash
kubectl get pods -n doca-system
# Ensure doca-pipeline-vf-test and doca-pipeline-enhanced are running
```

### DOCA Command Failures
- Check device availability: `ls /sys/class/net/ | grep mlx5`
- Verify VF creation: `cat /sys/class/net/enP12p1s0f0np0/device/sriov_numvfs`
- Check DOCA library access: `ls /opt/mellanox/doca/`

### Statistical Analysis Issues
```bash
# Install missing Python packages
pip3 install -r requirements.txt

# Run individual analysis
python3 -c "import pandas as pd; print(pd.read_csv('detailed_latency_results.csv').describe())"
```

## Thesis Integration

Use these results in your thesis:

1. **Performance Claims**: Support with confidence intervals
2. **Statistical Significance**: Report p-values and effect sizes  
3. **Measurement Precision**: Include standard deviations
4. **Reproducibility**: Document test parameters and iterations

## Expected Results Timeline

- Quick test: 2-3 minutes
- Individual script: 10-30 minutes each
- Complete test suite: 2-3 hours
- Statistical analysis: 5-10 minutes

EOF

echo "Setting up test data analysis environment..."

# Create a simple results viewer script
cat > view_results.sh << 'EOF'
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
EOF

chmod +x view_results.sh

# Create environment verification script
cat > verify_environment.sh << 'EOF'
#!/bin/bash

echo "DOCA Test Environment Verification"
echo "=================================="

# Check Kubernetes connectivity
echo "1. Checking Kubernetes connectivity..."
if kubectl cluster-info >/dev/null 2>&1; then
    echo "   ✓ Kubernetes cluster accessible"
else
    echo "   ✗ Kubernetes cluster not accessible"
    exit 1
fi

# Check DOCA pods
echo "2. Checking DOCA pods..."
VF_POD=$(kubectl get pods -n doca-system -l app=doca-pipeline-vf-test -o jsonpath="{.items[0].metadata.name}" 2>/dev/null)
PF_POD=$(kubectl get pods -n doca-system -l app=doca-pipeline-enhanced -o jsonpath="{.items[0].metadata.name}" 2>/dev/null)

if [ -n "$VF_POD" ]; then
    echo "   ✓ VF test pod found: $VF_POD"
else
    echo "   ✗ VF test pod not found"
fi

if [ -n "$PF_POD" ]; then
    echo "   ✓ Enhanced pipeline pod found: $PF_POD"
else
    echo "   ✗ Enhanced pipeline pod not found"
fi

# Check DOCA functionality
echo "3. Testing DOCA functionality..."
if [ -n "$VF_POD" ]; then
    test_result=$(kubectl exec $VF_POD -n doca-system -- bash -c "
        doca_eth_txq_send_ethernet_frames -d mlx5_2 -m FF:FF:FF:FF:FF:FF -l 60 >/dev/null 2>&1 && echo 'SUCCESS' || \
        doca_eth_txq_send_ethernet_frames -d mlx5_0 -m FF:FF:FF:FF:FF:FF -l 60 >/dev/null 2>&1 && echo 'SUCCESS' || \
        echo 'FAILED'
    " 2>/dev/null)
    
    if [ "$test_result" = "SUCCESS" ]; then
        echo "   ✓ DOCA ETH functionality working"
    else
        echo "   ✗ DOCA ETH functionality failed"
    fi
else
    echo "   - Skipping DOCA test (no pod available)"
fi

# Check system tools
echo "4. Checking system tools..."
for tool in bc python3 date; do
    if command -v $tool >/dev/null 2>&1; then
        echo "   ✓ $tool available"
    else
        echo "   ✗ $tool not found"
    fi
done

# Check Python packages
echo "5. Checking Python packages..."
if python3 -c "import pandas, numpy, scipy" >/dev/null 2>&1; then
    echo "   ✓ Required Python packages available"
else
    echo "   ✗ Missing Python packages (run: pip3 install -r requirements.txt)"
fi

echo ""
echo "Environment verification complete."
if [ -n "$VF_POD" ] && [ "$test_result" = "SUCCESS" ]; then
    echo "✓ Ready to run thesis tests"
else
    echo "✗ Environment needs attention before running tests"
fi
EOF

chmod +x verify_environment.sh

# Create final installation summary
echo ""
echo "Setup Complete!"
echo "=============="
echo ""
echo "Available scripts:"
echo "  - verify_environment.sh    : Check if everything is working"
echo "  - run_quick_test.sh        : Quick 2-minute validation test"
echo "  - scripts/run_all_thesis_tests.sh : Complete test suite (2-3 hours)"
echo "  - view_results.sh          : View test results"
echo "  - validate_results.sh      : Validate data quality"
echo ""
echo "Analysis tools:"
echo "  - statistical_analysis.py : Comprehensive statistical analysis"
echo "  - requirements.txt         : Python package dependencies"
echo ""
echo "Next steps:"
echo "1. Run: ./verify_environment.sh"
echo "2. Run: ./run_quick_test.sh (to verify basic functionality)"
echo "3. Run: ./scripts/run_all_thesis_tests.sh (for complete thesis data)"
echo "4. Run: python3 statistical_analysis.py (in thesis-results directory)"
echo ""
echo "All scripts are now executable and ready to use!"
EOF
