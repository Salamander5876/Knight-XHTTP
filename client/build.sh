#!/bin/bash

# Knight-XHTTP Client Build Script

set -e

echo "🏗️  Building Knight-XHTTP Client..."

# Colors
GREEN='\033[0;32m'
BLUE='\033[0;34m'
NC='\033[0m'

# Build for current platform
build_current() {
    echo -e "${BLUE}Building for current platform...${NC}"
    wails build
    echo -e "${GREEN}✅ Build complete!${NC}"
}

# Build for all platforms
build_all() {
    echo -e "${BLUE}Building for all platforms...${NC}"

    # Windows
    echo "Building for Windows..."
    GOOS=windows GOARCH=amd64 wails build -platform windows/amd64

    # Linux
    echo "Building for Linux..."
    GOOS=linux GOARCH=amd64 wails build -platform linux/amd64

    # macOS
    echo "Building for macOS..."
    GOOS=darwin GOARCH=amd64 wails build -platform darwin/amd64
    GOOS=darwin GOARCH=arm64 wails build -platform darwin/arm64

    echo -e "${GREEN}✅ All builds complete!${NC}"
}

# Parse arguments
case "${1:-current}" in
    current)
        build_current
        ;;
    all)
        build_all
        ;;
    *)
        echo "Usage: $0 {current|all}"
        exit 1
        ;;
esac
