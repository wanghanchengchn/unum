#!/bin/bash
# Complete deployment script that handles URL updates automatically

set -e

# Get the script directory and project root
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TEST_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"

# Define function list
FUNCTIONS=(A B C D E F G H I J K L M N O P)

echo "=========================================="
echo "Complete Knative Deployment for Unum real-app-4"
echo "=========================================="

cd "$TEST_DIR"

# Step 1: Initial deployment
echo ""
echo "[Phase 1] Initial deployment..."
"$SCRIPT_DIR/deploy.sh"

# Step 2: Get service URLs
echo ""
echo "[Phase 2] Retrieving service URLs..."
declare -A URLS
for func in "${FUNCTIONS[@]}"; do
    func_lower=$(echo "$func" | tr '[:upper:]' '[:lower:]')
    URLS[$func]=$(kubectl get ksvc "unum-real-app-4-$func_lower" -n default -o jsonpath='{.status.url}')
    echo "Function $func URL: ${URLS[$func]}"
done

# Step 3: Update function-url.yaml in build artifacts
echo ""
echo "[Phase 3] Updating function-url.yaml..."
{
    for func in "${FUNCTIONS[@]}"; do
        echo "$func: ${URLS[$func]}"
    done
} > "knative-build/A/function-url.yaml"

for func in "${FUNCTIONS[@]:1}"; do
    cp "knative-build/A/function-url.yaml" "knative-build/$func/function-url.yaml"
done

echo "✓ function-url.yaml updated"

# Step 4: Rebuild Docker images with updated URLs
echo ""
echo "[Phase 4] Rebuilding Docker images with updated URLs..."
"$SCRIPT_DIR/docker-build.sh"

# Step 5: Redeploy services
echo ""
echo "[Phase 5] Redeploying services..."

# Delete all services
SERVICE_NAMES=()
for func in "${FUNCTIONS[@]}"; do
    func_lower=$(echo "$func" | tr '[:upper:]' '[:lower:]')
    SERVICE_NAMES+=("unum-real-app-4-$func_lower")
done
kubectl delete ksvc "${SERVICE_NAMES[@]}" -n default --ignore-not-found

sleep 5

# Apply all service manifests
for func in "${FUNCTIONS[@]}"; do
    kubectl apply -f "knative/service-$func.yaml"
done

# Wait for services to be ready
echo ""
echo "[Phase 6] Waiting for services to be ready..."
for func in "${FUNCTIONS[@]}"; do
    func_lower=$(echo "$func" | tr '[:upper:]' '[:lower:]')
    kubectl wait --for=condition=Ready "ksvc/unum-real-app-4-$func_lower" -n default --timeout=300s
done

# Get final URL for function A
A_URL_FINAL=$(kubectl get ksvc unum-real-app-4-a -n default -o jsonpath='{.status.url}')

echo ""
echo "=========================================="
echo "✓ Complete deployment finished!"
echo ""
echo "Service URLs:"
echo "  Function A: $A_URL_FINAL"
echo ""
echo "To test the workflow:"
echo ""
echo "curl -X POST $A_URL_FINAL \\"
echo "  -H 'Content-Type: application/json' \\"
echo "  -d '{\"Data\":{\"Source\":\"http\",\"Value\":\"test-input\"}}'"
echo ""
echo "To cleanup the deployment:"
echo "  ./knative/cleanup.sh"
echo "=========================================="




