# DOCA Network Acceleration Project - Complete Setup Guide

A comprehensive implementation of NVIDIA DOCA (Data Center Infrastructure On a Chip Architecture) applications containerized with Podman and deployed on Kubernetes, with extensive performance testing for thesis research.

## 📋 Table of Contents

- [Overview](#overview)
- [Prerequisites](#prerequisites)
- [Project Structure](#project-structure)
- [Quick Start](#quick-start)
- [Detailed Setup](#detailed-setup)
- [Running Tests](#running-tests)
- [Deployment Options](#deployment-options)
- [Troubleshooting](#troubleshooting)

## 🎯 Overview

This project provides:
- **Containerized DOCA Applications**: ETH networking, compression, and common utilities
- **Kubernetes Deployment**: Complete K8s manifests for production deployment
- **Performance Testing Suite**: Statistical analysis tools for thesis research
- **SR-IOV Support**: Virtual Function (VF) testing for network acceleration
- **Automated Pipelines**: Build, test, and deploy automation scripts

## ⚙️ Prerequisites

### Hardware Requirements
- NVIDIA BlueField-2 DPU or compatible Mellanox ConnectX adapter
- ARM64 or x86_64 architecture
- Minimum 16GB RAM
- SR-IOV capable network interface

### Software Requirements
- Ubuntu 22.04 LTS (recommended)
- NVIDIA DOCA SDK 2.0+ installed at `/opt/mellanox/doca/`
- Podman 3.4+ or Docker 20.10+
- Kubernetes 1.24+ (for K8s deployment)
- Python 3.8+ with pip
- Build tools: `meson`, `ninja`, `gcc`

### Network Requirements
- InfiniBand/RoCE capable network interface
- PCI device accessible (typically `000c:01:00.0`)
- SR-IOV VFs configured (optional, for VF testing)

## 📁 Project Structure
```
doca-containers/
├── binaries/                    # Compiled DOCA application binaries
├── data/                        # Test data files
├── dockerfiles/                 # Container build definitions
│   ├── Dockerfile.doca-eth
│   ├── Dockerfile.doca-compress
│   └── Dockerfile.doca-common
|   └──*
├── exported-images/             # Exported container images
├── k8s-manifests/              # Kubernetes deployment files
│   ├── namespace.yaml
│   ├── doca-eth-deployment.yaml
│   ├── doca-pipeline-enhanced.yaml
│   └── doca-pipeline-vf-test.yaml
|   └──*
├── scripts/                     # Automation and test scripts
│   ├── build-all-doca.sh
│   ├── deploy-to-k8s.sh
│   ├── run_all_thesis_tests.sh
│   └── *_analysis.sh
|   └──*
├── thesis-results/             # Test results and statistics
├── complete-pipeline.sh        # End-to-end build pipeline
├── deploy-doca-k8s-pipeline.sh # K8s deployment pipeline
├── requirements.txt            # Python dependencies
└── statistical_analysis.py     # Data analysis tool
```

## Quick Start

### 1. Initial Setup
```bash
# Create project directory
mkdir -p ~/doca-containers
cd ~/doca-containers

# Create subdirectories
mkdir -p binaries data dockerfiles exported-images k8s-manifests scripts thesis-results

# Copy all project files to their respective directories
# (Place .sh files in root, Dockerfiles in dockerfiles/, .yaml in k8s-manifests/, etc.)
```

### 2. Build DOCA Applications
```bash
# Run the complete build pipeline
chmod +x complete-pipeline.sh
./complete-pipeline.sh
```

This script will:
- Build all DOCA sample applications from source
- Copy binaries to the `binaries/` directory
- Build container images
- Run basic functionality tests

### 3. Quick Functionality Test
```bash
# Test ETH capabilities
./scripts/test-all-eth.sh

# Test compression
./scripts/test-full-compression.sh
```

## Detailed Setup

### Step 1: Verify DOCA Installation
```bash
# Check DOCA installation
ls -la /opt/mellanox/doca/

# Verify DOCA samples
ls -la /opt/mellanox/doca/samples/

# Check network devices
ls /sys/class/net/ | grep -E "(mlx|enP)"
```

### Step 2: Build DOCA Applications Manually

If the automated pipeline fails, build manually:
```bash
cd /opt/mellanox/doca/samples

# Build ETH samples
cd doca_eth/eth_txq_send_ethernet_frames
meson /tmp/build_eth && ninja -C /tmp/build_eth

cd ../eth_txq_batch_send_ethernet_frames
meson /tmp/build_eth_batch && ninja -C /tmp/build_eth_batch

# Build compression samples
cd ../../doca_compress/compress_deflate
meson /tmp/build_compress && ninja -C /tmp/build_compress

cd ../decompress_deflate
meson /tmp/build_decompress && ninja -C /tmp/build_decompress

# Build common samples
cd ../../doca_common/pe_polling
meson /tmp/build_common && ninja -C /tmp/build_common

# Copy binaries
cd ~/doca-containers
cp /tmp/build_eth/doca_eth_txq_send_ethernet_frames binaries/
cp /tmp/build_eth_batch/doca_eth_txq_batch_send_ethernet_frames binaries/
cp /tmp/build_compress/doca_compress_deflate binaries/
cp /tmp/build_decompress/doca_decompress_deflate binaries/
cp /tmp/build_common/doca_pe_polling binaries/
```

### Step 3: Build Container Images
```bash
# Make build script executable
chmod +x scripts/build-all-doca.sh

# Build all containers
./scripts/build-all-doca.sh

# Verify images
podman images | grep doca
```

### Step 4: Test Containers Locally
```bash
# Test ETH container
podman run --rm --privileged --network host \
  -v /dev/infiniband:/dev/infiniband:rw \
  doca-eth:latest \
  doca_eth_txq_send_ethernet_frames -d mlx5_0 -m FF:FF:FF:FF:FF:FF -l 60

# Test compression container
mkdir -p data
echo "Test data for compression" > data/test.txt
podman run --rm --privileged \
  -v ~/doca-containers/data:/data:rw \
  doca-compress:latest \
  doca_compress_deflate -p 000c:01:00.0 -f /data/test.txt -o /data/output.dat -l 60
```

## Running Tests

### Setup Test Environment
```bash
# Install Python dependencies
pip3 install -r requirements.txt

# Setup test environment
chmod +x setup_test_environment.sh
./setup_test_environment.sh

# Verify environment
./verify_environment.sh
```

### Quick Performance Test (2-3 minutes)
```bash
chmod +x run_quick_test.sh
./run_quick_test.sh
```

### Comprehensive Thesis Tests (2-3 hours)
```bash
chmod +x scripts/run_all_thesis_tests.sh
./scripts/run_all_thesis_tests.sh
```

This will run:
- **Latency Analysis**: VF vs PF comparison (50+ iterations)
- **Throughput Testing**: Sustained performance measurement
- **Scaling Analysis**: Horizontal scaling evaluation (1-6 replicas)
- **Compression Efficiency**: Different data sizes and types
- **Resource Impact**: CPU/Memory utilization
- **Reliability Testing**: Error rates and success ratios

### Individual Test Scripts
```bash
# Detailed latency analysis
./scripts/latency_analysis_detailed.sh

# Throughput stress testing
./scripts/throughput_stress_test.sh

# Scaling performance
./scripts/scaling_performance_analysis.sh

# Compression efficiency
./scripts/compression_efficiency_test.sh

# Resource impact
./scripts/resource_impact_analysis.sh

# Network interface comparison
./scripts/network_interface_comparison.sh
```

### Analyze Results
```bash
# View results
./view_results.sh

# Validate data quality
./validate_results.sh

# Run statistical analysis
cd thesis-results
python3 ../statistical_analysis.py
```

## Deployment Options

### Option 1: Local Podman Deployment
```bash
# Run individual containers
./scripts/manage-containers.sh interactive-eth
./scripts/manage-containers.sh interactive-compress
```

### Option 2: Kubernetes Deployment

#### A. Deploy to Kubernetes
```bash
# Make deployment script executable
chmod +x deploy-doca-k8s-pipeline.sh

# Run complete deployment pipeline
./deploy-doca-k8s-pipeline.sh
```

This will:
1. Export container images
2. Load images to K8s runtime
3. Deploy applications to cluster
4. Verify deployment status

#### B. Manual Kubernetes Deployment
```bash
# Create namespace
kubectl apply -f k8s-manifests/namespace.yaml

# Deploy configuration
kubectl apply -f k8s-manifests/doca-config.yaml

# Deploy applications
kubectl apply -f k8s-manifests/doca-eth-deployment.yaml
kubectl apply -f k8s-manifests/doca-pipeline-enhanced.yaml
kubectl apply -f k8s-manifests/doca-pipeline-vf-test.yaml

# Verify deployment
kubectl get all -n doca-system
```

#### C. Monitor Kubernetes Deployment
```bash
chmod +x scripts/monitor-doca-k8s.sh

# Check status
./scripts/monitor-doca-k8s.sh status

# View logs
./scripts/monitor-doca-k8s.sh logs-eth

# Execute commands in pod
./scripts/monitor-doca-k8s.sh exec-eth

# Run ETH test
./scripts/monitor-doca-k8s.sh test-eth
```

### Option 3: SR-IOV Enhanced Deployment
```bash
# Configure SR-IOV (if not already configured)
echo 8 | sudo tee /sys/class/net/enP12p1s0f0np0/device/sriov_numvfs

# Deploy SR-IOV network attachment
kubectl apply -f k8s-manifests/sriov-network-attachment.yaml

# Deploy SR-IOV enabled pipeline
kubectl apply -f k8s-manifests/doca-pipeline-vf-test.yaml

# Verify VF functionality
kubectl logs -f deployment/doca-pipeline-vf-test -n doca-system
```

## Understanding Test Results

### Key Metrics

1. **Latency** (microseconds):
   - VF latency
   - PF latency
   - VF typically 20-25% faster

2. **Throughput** (operations/second):
   - Single VF
   - Linear scaling with replicas

3. **Compression**:
   - Processing time
   - Compression ratio

### Statistical Significance

Tests are designed for thesis-quality results:
- Minimum 30 samples per condition
- 95% confidence intervals
- T-tests for significance
- Cohen's d for effect size

## Thesis Integration

### Using Results in Your Thesis

1. **Performance Claims**: All results include confidence intervals
2. **Statistical Tests**: P-values and effect sizes provided
3. **Reproducibility**: All test parameters documented
4. **Data Quality**: Validation scripts ensure sufficient samples

### Generating Thesis Figures
```bash
# Export data to CSV
cd thesis-results
ls *.csv

# Use with your favorite plotting tool:
# - Python matplotlib/seaborn
# - R ggplot2
# - MATLAB
# - Excel/Google Sheets
```

## Additional Resources

### Test Results Files

After running tests, you'll find these key files in `thesis-results/`:

- `detailed_latency_results.csv` - Raw latency measurements with device info
- `throughput_stress_results.csv` - Sustained throughput data
- `scaling_performance_results.csv` - Horizontal scaling measurements
- `compression_efficiency_results.csv` - Compression ratios and timing
- `reliability_analysis_results.csv` - Error rates and success ratios
- `thesis_results_summary.txt` - Comprehensive summary for thesis
- `statistical_summary.txt` - Detailed statistics with confidence intervals

### Test Scripts Reference

| Script | Purpose | Duration | Iterations |
|--------|---------|----------|------------|
| `run_quick_test.sh` | Quick validation | 2-3 min | 5 |
| `latency_analysis_detailed.sh` | Detailed latency | 10-15 min | 50 |
| `throughput_stress_test.sh` | Throughput testing | 10-20 min | 5 durations |
| `scaling_performance_analysis.sh` | Scaling evaluation | 30-45 min | 10 per config |
| `compression_efficiency_test.sh` | Compression analysis | 15-20 min | 25 |
| `resource_impact_analysis.sh` | Resource monitoring | 5-10 min | 4 phases |
| `reliability_analysis.sh` | Error rate testing | 15-20 min | 1100 ops |
| `run_all_thesis_tests.sh` | Complete suite | 2-3 hours | All tests |


**Quick Reference Card**
```bash
# Essential Commands
./complete-pipeline.sh              # Build everything
./run_quick_test.sh                 # Quick test (3 min)
./scripts/run_all_thesis_tests.sh   # Full tests (2-3 hours)
./deploy-doca-k8s-pipeline.sh       # Deploy to K8s
./scripts/monitor-doca-k8s.sh status # Check K8s status
./view_results.sh                   # View test results
python3 statistical_analysis.py     # Analyze data
```

If you have any questions. Please contact via email ssimediya@gmail.com
