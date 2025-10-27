#!/bin/bash
# Deployment script for Knative

set -e

echo "=========================================="
echo "Deploying Unum test1 to Knative"
echo "=========================================="

cd ~/unum/tests/test1

# Check if AWS credentials secret exists
echo ""
echo "[1/4] Checking AWS credentials secret..."
if ! kubectl get secret aws-credentials -n default &> /dev/null; then
    echo "⚠ AWS credentials secret not found. Creating it..."
    echo "Please enter your AWS credentials:"
    read -p "AWS Access Key ID: " AWS_ACCESS_KEY_ID
    read -sp "AWS Secret Access Key: " AWS_SECRET_ACCESS_KEY
    echo ""
    
    kubectl create secret generic aws-credentials \
        --from-literal=access-key-id=$AWS_ACCESS_KEY_ID \
        --from-literal=secret-access-key=$AWS_SECRET_ACCESS_KEY \
        -n default
    
    echo "✓ AWS credentials secret created"
else
    echo "✓ AWS credentials secret already exists"
fi

# Deploy Knative services
echo ""
echo "[2/4] Deploying Knative service for function A..."
kubectl apply -f knative/service-A.yaml
echo "✓ Function A deployed"

echo ""
echo "[3/4] Deploying Knative service for function B..."
kubectl apply -f knative/service-B.yaml
echo "✓ Function B deployed"

# Wait for services to be ready
echo ""
echo "[4/4] Waiting for services to be ready..."
kubectl wait --for=condition=Ready ksvc/unum-test1-a -n default --timeout=300s
kubectl wait --for=condition=Ready ksvc/unum-test1-b -n default --timeout=300s

# Get service URLs
echo ""
echo "=========================================="
echo "Deployment completed successfully!"
echo ""
echo "Service URLs:"
A_URL=$(kubectl get ksvc unum-test1-a -n default -o jsonpath='{.status.url}')
B_URL=$(kubectl get ksvc unum-test1-b -n default -o jsonpath='{.status.url}')
echo "  Function A: $A_URL"
echo "  Function B: $B_URL"

# Update function-url.yaml with actual URLs
echo ""
echo "Updating function-url.yaml with actual service URLs..."
cat > function-url.yaml << EOF
A: $A_URL
B: $B_URL
EOF

# Update the function-url.yaml in the deployed services
# This would require rebuilding and redeploying, so we'll just print instructions
echo ""
echo "⚠ IMPORTANT: Update function-url.yaml in your build artifacts with these URLs:"
echo ""
echo "A: $A_URL"
echo "B: $B_URL"
echo ""
echo "Then rebuild and redeploy the images."
echo ""
echo "To test the workflow, run:"
echo "curl -X POST $A_URL -H 'Content-Type: application/json' -d '{\"Data\":{\"Source\":\"http\",\"Value\":\"\"}}'"
echo "=========================================="


