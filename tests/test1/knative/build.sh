#!/bin/bash
# Build script for Knative deployment of Unum test1

set -e

echo "=========================================="
echo "Building Unum test1 for Knative"
echo "=========================================="

# Step 0: Create a unum environment
echo ""
echo "[0/6] Creating unum environment..."
cd ~/unum/tests/test1
rm -rf common
mkdir common
cp ~/unum/runtime/* ~/unum/tests/test1/common

# Step 1: Compile the Unum workflow
echo ""
echo "[1/6] Compiling Unum workflow..."
cd ~/unum/tests/test1
python -m unum-cli compile --unum-template unum-template.yaml --workflow-type step-functions --workflow-definition unum-step-functions.json

# Step 2: Create build directories
echo ""
echo "[2/6] Creating build directories..."
rm -rf ~/unum/tests/test1/knative-build
mkdir -p ~/unum/tests/test1/knative-build/A
mkdir -p ~/unum/tests/test1/knative-build/B

# Step 3: Copy compiled Unum runtime and configs to build directories
echo ""
echo "[3/6] Copying Unum runtime files..."
cp -r ~/unum/tests/test1/.unum/A/* ~/unum/tests/test1/knative-build/A/
cp -r ~/unum/tests/test1/.unum/B/* ~/unum/tests/test1/knative-build/B/

# Step 4: Copy user app code
echo ""
echo "[4/6] Copying user application code..."
cp ~/unum/tests/test1/A/app.py ~/unum/tests/test1/knative-build/A/
cp ~/unum/tests/test1/A/requirements.txt ~/unum/tests/test1/knative-build/A/
cp ~/unum/tests/test1/B/app.py ~/unum/tests/test1/knative-build/B/
cp ~/unum/tests/test1/B/requirements.txt ~/unum/tests/test1/knative-build/B/

# Step 5: Copy Unum runtime modules
echo ""
echo "[5/6] Copying Unum runtime modules..."
for func in A B; do
    cp ~/unum/runtime/main.py ~/unum/tests/test1/knative-build/$func/
    cp ~/unum/runtime/unum.py ~/unum/tests/test1/knative-build/$func/
    cp ~/unum/runtime/faas_invoke_backend.py ~/unum/tests/test1/knative-build/$func/
    cp ~/unum/runtime/ds.py ~/unum/tests/test1/knative-build/$func/
    cp ~/unum/tests/test1/knative/flask_wrapper.py ~/unum/tests/test1/knative-build/$func/
    cp ~/unum/tests/test1/knative/Dockerfile.template ~/unum/tests/test1/knative-build/$func/Dockerfile
done

# Step 6: Create placeholder function-url.yaml (will be updated after deployment)
echo ""
echo "[6/6] Creating placeholder function-url.yaml..."
cat > ~/unum/tests/test1/knative-build/A/function-url.yaml << EOF
A: http://unum-test1-a.default.svc.cluster.local
B: http://unum-test1-b.default.svc.cluster.local
EOF

cp ~/unum/tests/test1/knative-build/A/function-url.yaml ~/unum/tests/test1/knative-build/B/function-url.yaml

echo ""
echo "=========================================="
echo "Build completed successfully!"
echo "Build artifacts are in: ~/unum/tests/test1/knative-build/"
echo ""
echo "Next steps:"
echo "1. Build Docker images: ./knative/docker-build.sh"
echo "2. Deploy to Knative: ./knative/deploy.sh"
echo "=========================================="


