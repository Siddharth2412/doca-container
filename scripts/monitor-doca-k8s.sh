#!/bin/bash

case "$1" in
    "status")
        echo "DOCA Kubernetes Status:"
        kubectl get all -n doca-system
        ;;
    "logs-eth")
        kubectl logs -f deployment/doca-eth-deployment -n doca-system
        ;;
    "logs-common")
        kubectl logs -f daemonset/doca-common-daemonset -n doca-system
        ;;
    "logs-compress")
        kubectl logs job/doca-compression-job -n doca-system
        ;;
    "exec-eth")
        POD=$(kubectl get pods -n doca-system -l app=doca-eth -o jsonpath="{.items[0].metadata.name}")
        kubectl exec -it $POD -n doca-system -- /bin/bash
        ;;
    "test-eth")
        POD=$(kubectl get pods -n doca-system -l app=doca-eth -o jsonpath="{.items[0].metadata.name}")
        kubectl exec $POD -n doca-system -- doca_eth_txq_send_ethernet_frames -d mlx5_0 -m FF:FF:FF:FF:FF:FF -l 60
        ;;
    "cleanup")
        echo "Cleaning up DOCA resources..."
        kubectl delete namespace doca-system
        ;;
    *)
        echo "Usage: $0 {status|logs-eth|logs-common|logs-compress|exec-eth|test-eth|cleanup}"
        echo ""
        echo "Commands:"
        echo "  status      - Show all DOCA resources"
        echo "  logs-eth    - Stream ETH application logs"
        echo "  logs-common - Stream Common application logs"
        echo "  logs-compress - Show compression job logs"
        echo "  exec-eth    - Execute shell in ETH pod"
        echo "  test-eth    - Run ETH test in pod"
        echo "  cleanup     - Remove all DOCA resources"
        ;;
esac
