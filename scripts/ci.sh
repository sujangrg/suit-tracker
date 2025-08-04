#!/bin/bash
set -e

echo "🚀 Starting Suit Tracker CI/CD Pipeline..."

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

print_step() {
    echo -e "${YELLOW}📋 $1${NC}"
}

print_success() {
    echo -e "${GREEN}✅ $1${NC}"
}

print_error() {
    echo -e "${RED}❌ $1${NC}"
}

# Step 1: Quality Checks
print_step "Running quality checks..."
deno lint
deno fmt --check
deno check **/*.ts
print_success "Quality checks passed"

# Step 2: Run Tests
print_step "Running tests..."
cd server && deno test --allow-net --allow-read --allow-write --allow-ffi --allow-env
cd ../client && deno task test
cd ..
print_success "All tests passed"

# Step 3: Build Applications (for verification)
print_step "Building applications for verification..."
deno task build
print_success "Build verification completed"

# Step 4: Build Docker Images (multi-stage from source)
print_step "Building Docker images from source..."
docker build -f Dockerfile.server -t suittracker-server:latest .
docker build -f Dockerfile.client -t suittracker-client:latest .
print_success "Multi-stage Docker images built from source"

# Step 5: Test Docker Images
print_step "Testing multi-stage Docker images..."
docker run -d --name test-server -p 8081:8080 suittracker-server:latest
sleep 10

# Test server health
if curl -f http://localhost:8081/_health > /dev/null 2>&1; then
    print_success "Server health check passed"
else
    print_error "Server health check failed"
    docker logs test-server
    docker stop test-server && docker rm test-server
    exit 1
fi

docker stop test-server && docker rm test-server

# Step 6: Security Scan (if trivy is installed)
if command -v trivy &> /dev/null; then
    print_step "Running security scan..."
    trivy fs .
    print_success "Security scan completed"
else
    echo -e "${YELLOW}⚠️  Trivy not found, skipping security scan${NC}"
fi

print_success "🎉 Multi-stage CI Pipeline completed successfully!"
echo ""
echo "Next steps:"
echo "  • Run: docker-compose up -d (builds from source automatically)"
echo "  • Access: http://localhost (client) and http://localhost:8080 (server)"
echo "  • Health: http://localhost:8080/_health"
echo ""
echo "Build process:"
echo "  ✅ Server: Built from Deno source → Linux binary"
echo "  ✅ Client: Built from React source → Static assets"
echo "  ✅ All artifacts packaged in optimized containers"
