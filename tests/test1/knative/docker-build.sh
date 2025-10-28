#!/bin/bash
# Docker build script for Knative deployment

set -e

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

# Navigate to build directory
cd ~/unum/tests/test1

# Check if knative-build exists
if [ ! -d "knative-build" ]; then
    echo "Error: knative-build directory not found. Please run ./knative/build.sh first."
    exit 1
fi

# Build Docker image for function A
echo ""
echo "[1/4] Building Docker image for function A..."
cd knative-build/A
docker build -t $DOCKERHUB_USERNAME/unum-test1-a:latest .
echo "✓ Function A image built: $DOCKERHUB_USERNAME/unum-test1-a:latest"

# Build Docker image for function B
echo ""
echo "[2/4] Building Docker image for function B..."
cd ../B
docker build -t $DOCKERHUB_USERNAME/unum-test1-b:latest .
echo "✓ Function B image built: $DOCKERHUB_USERNAME/unum-test1-b:latest"

# Push images to DockerHub
echo ""
echo "[3/4] Pushing function A to DockerHub..."
docker push $DOCKERHUB_USERNAME/unum-test1-a:latest
echo "✓ Function A pushed to DockerHub"

echo ""
echo "[4/4] Pushing function B to DockerHub..."
docker push $DOCKERHUB_USERNAME/unum-test1-b:latest
echo "✓ Function B pushed to DockerHub"

cd ../..

echo ""
echo "=========================================="
echo "Docker images built and pushed successfully!"
echo ""
echo "Images:"
echo "  - $DOCKERHUB_USERNAME/unum-test1-a:latest"
echo "  - $DOCKERHUB_USERNAME/unum-test1-b:latest"
echo ""
echo "⚠ IMPORTANT: Update your service-A.yaml and service-B.yaml"
echo "   Change image to: $DOCKERHUB_USERNAME/unum-test1-a:latest"
echo "   Change image to: $DOCKERHUB_USERNAME/unum-test1-b:latest"
echo ""
echo "Next step: Update YAML files and deploy with ./knative/deploy-complete.sh"
echo "=========================================="


