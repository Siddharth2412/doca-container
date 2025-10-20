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
