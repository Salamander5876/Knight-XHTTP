.PHONY: install dev build build-all clean

# Install dependencies
install:
	@echo "📦 Installing dependencies..."
	@cd frontend && npm install
	@go mod download
	@echo "✅ Dependencies installed"

# Run development server
dev:
	@echo "🚀 Starting development server..."
	@wails dev

# Build for current platform
build:
	@echo "🏗️  Building for current platform..."
	@wails build
	@echo "✅ Build complete!"

# Build for all platforms
build-all:
	@echo "🏗️  Building for all platforms..."
	@GOOS=windows GOARCH=amd64 wails build -platform windows/amd64
	@GOOS=linux GOARCH=amd64 wails build -platform linux/amd64
	@GOOS=darwin GOARCH=amd64 wails build -platform darwin/amd64
	@GOOS=darwin GOARCH=arm64 wails build -platform darwin/arm64
	@echo "✅ All builds complete!"

# Clean build artifacts
clean:
	@echo "🧹 Cleaning build artifacts..."
	@rm -rf build/bin
	@rm -rf frontend/dist
	@rm -rf frontend/node_modules
	@echo "✅ Clean complete!"

# Run tests
test:
	@echo "🧪 Running tests..."
	@go test ./...
	@echo "✅ Tests complete!"
