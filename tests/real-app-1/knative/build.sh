#!/bin/bash
# Build script for Knative deployment of Unum real-app-1

set -e

# Get the script directory and project root
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TEST_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"
UNUM_ROOT="$(cd "$TEST_DIR/../.." && pwd)"
RUNTIME_DIR="$UNUM_ROOT/runtime"

# Define function list
FUNCTIONS=(A B C D E F G)

echo "=========================================="
echo "Building Unum real-app-1 for Knative"
echo "=========================================="
echo "Project root: $UNUM_ROOT"
echo "Test directory: $TEST_DIR"
echo ""

# Step 0: Create a unum environment
echo "[0/6] Creating unum environment..."
cd "$TEST_DIR"
rm -rf common
mkdir common
cp "$RUNTIME_DIR"/* common/

# Step 1: Compile the Unum workflow
echo ""
echo "[1/6] Compiling Unum workflow..."
cd "$TEST_DIR"
python -m unum-cli compile --unum-template unum-template.yaml --workflow-type step-functions --workflow-definition unum-step-functions.json

# Step 2: Create build directories
echo ""
echo "[2/6] Creating build directories..."
rm -rf "$TEST_DIR/knative-build"
for func in "${FUNCTIONS[@]}"; do
    mkdir -p "$TEST_DIR/knative-build/$func"
done

# Step 3: Copy compiled Unum runtime and configs to build directories
echo ""
echo "[3/6] Copying Unum runtime files..."
for func in "${FUNCTIONS[@]}"; do
    cp -r "$TEST_DIR/.unum/$func"/* "$TEST_DIR/knative-build/$func/"
done

# Step 4: Copy user app code
echo ""
echo "[4/6] Copying user application code..."
for func in "${FUNCTIONS[@]}"; do
    cp "$TEST_DIR/$func/app.py" "$TEST_DIR/knative-build/$func/"
    if [ -f "$TEST_DIR/$func/requirements.txt" ]; then
        cp "$TEST_DIR/$func/requirements.txt" "$TEST_DIR/knative-build/$func/"
    else
        touch "$TEST_DIR/knative-build/$func/requirements.txt"
    fi
done

# Step 5: Copy Unum runtime modules
echo ""
echo "[5/6] Copying Unum runtime modules..."
RUNTIME_FILES=("main.py" "unum.py" "faas_invoke_backend.py" "ds.py")
for func in "${FUNCTIONS[@]}"; do
    for file in "${RUNTIME_FILES[@]}"; do
        cp "$RUNTIME_DIR/$file" "$TEST_DIR/knative-build/$func/"
    done
    cp "$SCRIPT_DIR/flask_wrapper.py" "$TEST_DIR/knative-build/$func/"
    cp "$SCRIPT_DIR/Dockerfile.template" "$TEST_DIR/knative-build/$func/Dockerfile"
done

# Step 6: Create placeholder function-url.yaml (will be updated after deployment)
echo ""
echo "[6/6] Creating placeholder function-url.yaml..."
{
    for func in "${FUNCTIONS[@]}"; do
        func_lower=$(echo "$func" | tr '[:upper:]' '[:lower:]')
        echo "$func: http://unum-real-app-1-$func_lower.default.svc.cluster.local"
    done
} > "$TEST_DIR/knative-build/A/function-url.yaml"

for func in "${FUNCTIONS[@]:1}"; do
    cp "$TEST_DIR/knative-build/A/function-url.yaml" "$TEST_DIR/knative-build/$func/function-url.yaml"
done

echo ""
echo "=========================================="
echo "Build completed successfully!"
echo "Build artifacts are in: $TEST_DIR/knative-build/"
echo ""
echo "Next steps:"
echo "1. Build Docker images: ./knative/docker-build.sh"
echo "2. Deploy to Knative: ./knative/deploy-complete.sh"
echo "=========================================="




