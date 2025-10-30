#!/bin/bash
# Docker build script for Knative deployment

set -e

# Get the script directory and project root
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TEST_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"

# Define function list
FUNCTIONS=(A B C D E F G H I J K L M N O P)

echo "=========================================="
echo "Building Docker images for Knative"
echo "=========================================="

# Ask for DockerHub username
read -p "Enter your DockerHub username: " DOCKERHUB_USERNAME

if [ -z "$DOCKERHUB_USERNAME" ]; then
    echo "Error: DockerHub username cannot be empty"
    exit 1
fi

# Check if logged in to DockerHub
echo ""
echo "Checking DockerHub login..."
if ! docker info | grep -q "Username: $DOCKERHUB_USERNAME"; then
    echo "Please login to DockerHub:"
    docker login
fi

# Navigate to test directory
cd "$TEST_DIR"

# Check if knative-build exists
if [ ! -d "knative-build" ]; then
    echo "Error: knative-build directory not found. Please run ./knative/build.sh first."
    exit 1
fi

# Build and push images for all functions
TOTAL_STEPS=$((${#FUNCTIONS[@]} * 2))
for i in "${!FUNCTIONS[@]}"; do
    func="${FUNCTIONS[$i]}"
    func_lower=$(echo "$func" | tr '[:upper:]' '[:lower:]')
    
    echo ""
    echo "[$((i*2+1))/$TOTAL_STEPS] Building Docker image for function $func..."
    cd "knative-build/$func"
    docker build -t "$DOCKERHUB_USERNAME/unum-real-app-4-$func_lower:latest" .
    echo "✓ Function $func image built: $DOCKERHUB_USERNAME/unum-real-app-4-$func_lower:latest"
    
    echo ""
    echo "[$((i*2+2))/$TOTAL_STEPS] Pushing function $func to DockerHub..."
    docker push "$DOCKERHUB_USERNAME/unum-real-app-4-$func_lower:latest"
    echo "✓ Function $func pushed to DockerHub"
    
    cd "$TEST_DIR"
done

echo ""
echo "=========================================="
echo "Docker images built and pushed successfully!"
echo ""
echo "Images:"
for func in "${FUNCTIONS[@]}"; do
    func_lower=$(echo "$func" | tr '[:upper:]' '[:lower:]')
    echo "  - $DOCKERHUB_USERNAME/unum-real-app-4-$func_lower:latest"
done
echo ""
echo "⚠ IMPORTANT: Update your service YAML files with your DockerHub username"
echo "   Change image to: $DOCKERHUB_USERNAME/unum-real-app-4-<function>:latest"
echo ""
echo "Next step: Deploy with ./knative/deploy-complete.sh"
echo "=========================================="





