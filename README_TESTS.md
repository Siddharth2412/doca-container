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

