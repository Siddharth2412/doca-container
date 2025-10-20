#!/bin/bash
echo "=== Compression Analysis ==="

kubectl exec $(kubectl get pods -n doca-system -l app=doca-pipeline-enhanced -o jsonpath="{.items[0].metadata.name}") -c compression-processor -n doca-system -- bash -c "
  # Test different data sizes and types
  for size in 1024 4096 16384 65536; do
    dd if=/dev/urandom of=/tmp/test_\$size.dat bs=\$size count=1 2>/dev/null
    
    start=\$(date +%s%6N)
    doca_compress_deflate -p 000c:01:00.0 -f /tmp/test_\$size.dat -o /tmp/compressed_\$size.dat -l 60 >/dev/null 2>&1
    end=\$(date +%s%6N)
    
    original_size=\$(wc -c < /tmp/test_\$size.dat)
    compressed_size=\$(wc -c < /tmp/compressed_\$size.dat)
    ratio=\$(echo \"scale=2; \$compressed_size * 100 / \$original_size\" | bc)
    time=\$((\$end - \$start))
    
    echo \"Size: \$size bytes, Compression: \$ratio%, Time: \$time μs\"
  done
"
