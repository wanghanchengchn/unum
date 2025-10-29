#!/bin/bash
# Cleanup script to remove all artifacts created by build/deploy scripts
# This script safely removes:
#   - Local build artifacts (knative-build/, common/, .unum/)
#   - Local Docker images
#   - Knative services and related resources

set -e

# Get the script directory and project root
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TEST_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"

# Define function list
FUNCTIONS=(A B C D E F G)

echo "=========================================="
echo "Cleanup Script for Unum real-app-1"
echo "=========================================="
echo ""
echo "This script will remove:"
echo "  1. Local build artifacts (knative-build/, common/, .unum/)"
echo "  2. Local Docker images (7 images)"
echo "  3. Knative services in the cluster (7 services)"
echo ""
echo "⚠️  WARNING: This will delete build artifacts and stop running services!"
echo "✅  Your source code and configuration files will NOT be affected."
echo "✅  All removed items can be recreated by re-running the build scripts."
echo ""
read -p "Do you want to continue? (yes/no): " CONFIRM

if [[ "$CONFIRM" != "yes" && "$CONFIRM" != "y" ]]; then
    echo "Cleanup cancelled."
    exit 0
fi

echo ""
echo "Starting cleanup..."

# Step 1: Delete Knative services
echo ""
echo "[1/4] Removing Knative services..."
cd "$TEST_DIR"

SERVICE_DELETED=false
for func in "${FUNCTIONS[@]}"; do
    func_lower=$(echo "$func" | tr '[:upper:]' '[:lower:]')
    if kubectl get ksvc "unum-real-app-1-$func_lower" -n default &>/dev/null; then
        kubectl delete ksvc "unum-real-app-1-$func_lower" -n default --ignore-not-found
        echo "  ✓ Deleted service: unum-real-app-1-$func_lower"
        SERVICE_DELETED=true
    else
        echo "  ⊘ Service not found: unum-real-app-1-$func_lower (skipped)"
    fi
done

if [ "$SERVICE_DELETED" = true ]; then
    echo "  Waiting for services to be fully removed..."
    sleep 3
fi

# Step 2: Delete local Docker images
echo ""
echo "[2/4] Removing local Docker images..."

# Try to get DockerHub username from existing images
DOCKERHUB_USERNAME=""
for func in "${FUNCTIONS[@]}"; do
    func_lower=$(echo "$func" | tr '[:upper:]' '[:lower:]')
    if docker images --format "{{.Repository}}" | grep -q "unum-real-app-1-$func_lower"; then
        DOCKERHUB_USERNAME=$(docker images --format "{{.Repository}}" | grep "unum-real-app-1-$func_lower" | cut -d'/' -f1 | head -n1)
        break
    fi
done

if [ -z "$DOCKERHUB_USERNAME" ]; then
    echo "  ⚠️  Could not auto-detect DockerHub username from existing images."
    read -p "  Enter your DockerHub username (or press Enter to skip Docker cleanup): " DOCKERHUB_USERNAME
fi

if [ -n "$DOCKERHUB_USERNAME" ]; then
    IMAGE_DELETED=false
    for func in "${FUNCTIONS[@]}"; do
        func_lower=$(echo "$func" | tr '[:upper:]' '[:lower:]')
        IMAGE_NAME="$DOCKERHUB_USERNAME/unum-real-app-1-$func_lower:latest"
        if docker images --format "{{.Repository}}:{{.Tag}}" | grep -q "^$IMAGE_NAME$"; then
            docker rmi "$IMAGE_NAME" 2>/dev/null || echo "  ⚠️  Failed to remove: $IMAGE_NAME"
            echo "  ✓ Removed image: $IMAGE_NAME"
            IMAGE_DELETED=true
        else
            echo "  ⊘ Image not found: $IMAGE_NAME (skipped)"
        fi
    done
    
    if [ "$IMAGE_DELETED" = false ]; then
        echo "  No Docker images found to remove."
    fi
else
    echo "  Skipping Docker image cleanup."
fi

# Step 3: Delete build artifacts
echo ""
echo "[3/4] Removing build artifacts..."

REMOVED_COUNT=0

if [ -d "$TEST_DIR/knative-build" ]; then
    rm -rf "$TEST_DIR/knative-build"
    echo "  ✓ Removed: knative-build/"
    REMOVED_COUNT=$((REMOVED_COUNT + 1))
else
    echo "  ⊘ Not found: knative-build/ (skipped)"
fi

if [ -d "$TEST_DIR/common" ]; then
    rm -rf "$TEST_DIR/common"
    echo "  ✓ Removed: common/"
    REMOVED_COUNT=$((REMOVED_COUNT + 1))
else
    echo "  ⊘ Not found: common/ (skipped)"
fi

if [ -d "$TEST_DIR/.unum" ]; then
    rm -rf "$TEST_DIR/.unum"
    echo "  ✓ Removed: .unum/"
    REMOVED_COUNT=$((REMOVED_COUNT + 1))
else
    echo "  ⊘ Not found: .unum/ (skipped)"
fi

if [ $REMOVED_COUNT -eq 0 ]; then
    echo "  No build artifacts found to remove."
fi

# Step 4: Summary
echo ""
echo "[4/4] Cleanup summary..."
echo ""
echo "=========================================="
echo "✓ Cleanup completed!"
echo "=========================================="
echo ""
echo "Cleaned up:"
echo "  - Knative services (if any existed)"
echo "  - Local Docker images (if any existed)"
echo "  - Build artifacts: knative-build/, common/, .unum/"
echo ""
echo "Preserved (untouched):"
echo "  - Source code: A/, B/, C/, D/, E/, F/, G/"
echo "  - Configuration: unum-template.yaml, service-*.yaml"
echo "  - Scripts: build.sh, docker-build.sh, deploy.sh, deploy-complete.sh"
echo "  - DockerHub remote images (not deleted)"
echo ""
echo "To rebuild everything, run:"
echo "  1. ./knative/build.sh"
echo "  2. ./knative/docker-build.sh"
echo "  3. ./knative/deploy-complete.sh"
echo "=========================================="

