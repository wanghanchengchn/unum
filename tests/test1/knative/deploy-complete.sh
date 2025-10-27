#!/bin/bash
# Complete deployment script that handles URL updates automatically

set -e

echo "=========================================="
echo "Complete Knative Deployment for Unum test1"
echo "=========================================="

cd ~/unum/tests/test1

# Step 1: Initial deployment
echo ""
echo "[Phase 1] Initial deployment..."
./knative/deploy.sh

# Step 2: Get service URLs
echo ""
echo "[Phase 2] Retrieving service URLs..."
A_URL=$(kubectl get ksvc unum-test1-a -n default -o jsonpath='{.status.url}')
B_URL=$(kubectl get ksvc unum-test1-b -n default -o jsonpath='{.status.url}')

echo "Function A URL: $A_URL"
echo "Function B URL: $B_URL"

# Step 3: Update function-url.yaml in build artifacts
echo ""
echo "[Phase 3] Updating function-url.yaml..."
cat > knative-build/A/function-url.yaml << EOF
A: $A_URL
B: $B_URL
EOF

cp knative-build/A/function-url.yaml knative-build/B/function-url.yaml

echo "✓ function-url.yaml updated"

# Step 4: Rebuild Docker images with updated URLs
echo ""
echo "[Phase 4] Rebuilding Docker images with updated URLs..."
./knative/docker-build.sh

# Step 5: Redeploy services
echo ""
echo "[Phase 5] Redeploying services..."
kubectl delete ksvc unum-test1-a unum-test1-b -n default --ignore-not-found
sleep 5
kubectl apply -f knative/service-A.yaml
kubectl apply -f knative/service-B.yaml

# Wait for services to be ready
echo ""
echo "[Phase 6] Waiting for services to be ready..."
kubectl wait --for=condition=Ready ksvc/unum-test1-a -n default --timeout=300s
kubectl wait --for=condition=Ready ksvc/unum-test1-b -n default --timeout=300s

# Final URLs (should be the same)
A_URL_FINAL=$(kubectl get ksvc unum-test1-a -n default -o jsonpath='{.status.url}')
B_URL_FINAL=$(kubectl get ksvc unum-test1-b -n default -o jsonpath='{.status.url}')

echo ""
echo "=========================================="
echo "✓ Complete deployment finished!"
echo ""
echo "Service URLs:"
echo "  Function A: $A_URL_FINAL"
echo "  Function B: $B_URL_FINAL"
echo ""
echo "To test the workflow:"
echo ""
echo "curl -X POST $A_URL_FINAL \\"
echo "  -H 'Content-Type: application/json' \\"
echo "  -d '{\"Data\":{\"Source\":\"http\",\"Value\":\"test-input\"}}'"
echo ""
echo "=========================================="


