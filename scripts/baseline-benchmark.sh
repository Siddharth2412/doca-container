#!/bin/bash
echo "=== Baseline Comparison ==="

# Test standard networking (without DOCA)
kubectl run baseline-test --image=ubuntu:20.04 --rm -it --restart=Never -- bash -c "
  apt update && apt install -y netcat-openbsd time
  
  # Standard network operations
  for i in {1..10}; do
    start=\$(date +%s%6N)
    echo 'test data' | nc -l -p 8080 &
    NC_PID=\$!
    echo 'test data' | nc localhost 8080 >/dev/null 2>&1
    kill \$NC_PID 2>/dev/null
    end=\$(date +%s%6N)
    echo 'Standard networking \$i: '\$((\$end - \$start))' microseconds'
  done
"
