#!/bin/bash
# Basic deployment script for Knative

set -e

# Get the script directory and project root
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TEST_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"

# Define function list
FUNCTIONS=(A B C D E F G H I J K L M N O P)

echo "=========================================="
echo "Deploying Unum real-app-4 to Knative"
echo "=========================================="

cd "$TEST_DIR"

# Check if service YAML files exist
if [ ! -f "knative/service-A.yaml" ]; then
    echo "Error: Service YAML files not found in knative/ directory"
    exit 1
fi

# Deploy all services
echo ""
echo "Deploying services..."
for func in "${FUNCTIONS[@]}"; do
    kubectl apply -f "knative/service-$func.yaml"
done

# Wait for services to be ready
echo ""
echo "Waiting for services to be ready..."
for func in "${FUNCTIONS[@]}"; do
    func_lower=$(echo "$func" | tr '[:upper:]' '[:lower:]')
    kubectl wait --for=condition=Ready "ksvc/unum-real-app-4-$func_lower" -n default --timeout=300s
done

# Get service URLs
echo ""
echo "=========================================="
echo "✓ Deployment completed!"
echo ""
echo "Service URLs:"

# Declare associative array for URLs
declare -A URLS
for func in "${FUNCTIONS[@]}"; do
    func_lower=$(echo "$func" | tr '[:upper:]' '[:lower:]')
    URLS[$func]=$(kubectl get ksvc "unum-real-app-4-$func_lower" -n default -o jsonpath='{.status.url}')
    echo "  Function $func: ${URLS[$func]}"
done

echo ""
echo "⚠ IMPORTANT: Update function-url.yaml with these URLs and rebuild/redeploy"
echo "   Or use ./knative/deploy-complete.sh for automatic URL update"
echo "=========================================="




