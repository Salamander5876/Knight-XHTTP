# Knight-XHTTP Development Guide

## Development Environment Setup

### Prerequisites

#### For Server Development
- Linux (Ubuntu/Debian recommended) or WSL2
- Bash shell
- Text editor (VS Code, vim, etc.)

#### For Client Development
- Go 1.21 or higher
- Node.js 18+ and npm
- Wails CLI v2
- C compiler (gcc/clang)

### Installing Dependencies

#### Install Go
```bash
wget https://go.dev/dl/go1.21.5.linux-amd64.tar.gz
sudo tar -C /usr/local -xzf go1.21.5.linux-amd64.tar.gz
echo 'export PATH=$PATH:/usr/local/go/bin' >> ~/.bashrc
source ~/.bashrc
```

#### Install Node.js
```bash
curl -fsSL https://deb.nodesource.com/setup_18.x | sudo -E bash -
sudo apt install -y nodejs
```

#### Install Wails
```bash
go install github.com/wailsapp/wails/v2/cmd/wails@latest
```

#### Install Build Dependencies

**Linux**:
```bash
# Ubuntu/Debian
sudo apt install build-essential libgtk-3-dev libwebkit2gtk-4.0-dev

# Fedora
sudo dnf install gtk3-devel webkit2gtk3-devel
```

**macOS**:
```bash
xcode-select --install
```

**Windows**:
Install [TDM-GCC](https://jmeubank.github.io/tdm-gcc/) or MinGW-w64

## Project Structure

```
Knight-XHTTP/
├── server/                 # Server-side scripts
│   ├── scripts/           # Installation and management scripts
│   │   ├── install.sh     # Main installation script
│   │   ├── manage.sh      # Server management
│   │   └── uninstall.sh   # Uninstallation
│   ├── configs/           # Configuration templates
│   └── utils/             # Utility scripts
│
├── client/                # Client application
│   ├── cmd/              # Entry point
│   ├── internal/         # Internal packages
│   │   ├── core/         # Xray-core integration
│   │   ├── config/       # Configuration management
│   │   ├── ui/           # UI components
│   │   └── tray/         # System tray
│   ├── frontend/         # Web frontend (Svelte)
│   │   ├── src/
│   │   │   ├── components/
│   │   │   └── App.svelte
│   │   └── package.json
│   ├── assets/           # Icons, resources
│   ├── build/            # Build outputs
│   ├── go.mod
│   ├── main.go
│   └── wails.json
│
└── docs/                 # Documentation
    ├── server-installation.md
    ├── client-guide.md
    └── troubleshooting.md
```

## Development Workflow

### Server Development

#### Testing Server Scripts

```bash
cd server/scripts

# Test installation on a clean VM or container
vagrant up  # or docker run
./install.sh

# Test management functions
./manage.sh

# Verify configuration
cat /usr/local/etc/xray/config.json | jq
```

#### Debugging Server Issues

```bash
# Enable debug logging
# Edit /usr/local/etc/xray/config.json
"log": {
  "loglevel": "debug"
}

# Restart and watch logs
sudo systemctl restart xray
sudo journalctl -u xray -f
```

#### Testing Configuration Changes

```bash
# Validate config before applying
xray run -test -c /usr/local/etc/xray/config.json

# Apply changes
sudo systemctl reload xray
```

### Client Development

#### Initial Setup

```bash
cd client

# Install Go dependencies
go mod download

# Install frontend dependencies
cd frontend
npm install
cd ..
```

#### Development Mode

```bash
# Start development server with hot reload
wails dev
```

This starts:
- Go backend with hot reload
- Vite dev server for frontend
- Automatic browser window

#### Frontend Development

```bash
cd client/frontend

# Start Vite dev server independently
npm run dev

# Build frontend
npm run build
```

#### Testing Backend

```bash
cd client

# Run tests
go test ./...

# Run specific test
go test ./internal/core -v

# Run with coverage
go test ./... -cover
```

#### Building

```bash
cd client

# Build for current platform
wails build

# Build for specific platform
wails build -platform windows/amd64
wails build -platform linux/amd64
wails build -platform darwin/amd64
```

#### Using Makefile

```bash
# Install dependencies
make install

# Start dev server
make dev

# Build current platform
make build

# Build all platforms
make build-all

# Run tests
make test

# Clean build artifacts
make clean
```

## Code Style and Guidelines

### Shell Scripts (Server)

- Use `#!/bin/bash` shebang
- Enable strict mode: `set -e`
- Use meaningful variable names in UPPERCASE
- Add comments for complex logic
- Validate all inputs
- Provide user feedback with colored output

Example:
```bash
#!/bin/bash
set -e

GREEN='\033[0;32m'
NC='\033[0m'

print_success() {
    echo -e "${GREEN}$1${NC}"
}

validate_input() {
    if [[ -z "$1" ]]; then
        echo "Error: Input required"
        exit 1
    fi
}
```

### Go Code (Client)

- Follow [Effective Go](https://go.dev/doc/effective_go)
- Use `gofmt` for formatting
- Run `golint` and `go vet`
- Write tests for all public functions
- Document exported functions
- Use meaningful package names

Example:
```go
// Package core provides Xray-core integration
package core

// XrayCore manages the Xray-core process
type XrayCore struct {
    // cmd is the running Xray process
    cmd *exec.Cmd
}

// Start starts the Xray process with the given configuration.
// Returns an error if the process fails to start.
func (x *XrayCore) Start(config *ConnectionConfig) error {
    // Implementation
}
```

### Frontend Code (Svelte)

- Use consistent component structure
- Follow Svelte style guide
- Use TypeScript for type safety (optional)
- Keep components small and focused
- Use props for component communication

Example:
```svelte
<script>
  export let title = 'Default Title';
  export let onAction;

  function handleClick() {
    if (onAction) {
      onAction();
    }
  }
</script>

<button on:click={handleClick}>
  {title}
</button>

<style>
  button {
    /* styles */
  }
</style>
```

## Testing

### Server Testing

#### Manual Testing
```bash
# Test on clean VPS
./install.sh

# Verify service is running
systemctl status xray

# Test connection with client
```

#### Automated Testing
```bash
# Use Vagrant or Docker for reproducible tests
vagrant up
vagrant ssh -c "sudo /vagrant/install.sh"
vagrant destroy
```

### Client Testing

#### Unit Tests
```bash
# Run all tests
go test ./...

# Run specific package
go test ./internal/core -v

# With coverage
go test ./... -coverprofile=coverage.out
go tool cover -html=coverage.out
```

#### Integration Tests
```bash
# Test Xray integration
go test ./internal/core -tags=integration
```

#### UI Testing
```bash
# Manual testing in dev mode
wails dev

# Build and test production
wails build
./build/bin/knight-xhttp
```

## Debugging

### Server Debugging

```bash
# Enable verbose logging
xray run -c /usr/local/etc/xray/config.json -loglevel debug

# Capture network traffic
sudo tcpdump -i eth0 port 443 -w capture.pcap

# Monitor resource usage
htop
iotop
```

### Client Debugging

#### Go Backend

```bash
# Use delve debugger
go install github.com/go-delve/delve/cmd/dlv@latest
dlv debug cmd/main.go
```

In VS Code, use launch.json:
```json
{
  "version": "0.2.0",
  "configurations": [
    {
      "name": "Debug Knight-XHTTP",
      "type": "go",
      "request": "launch",
      "mode": "debug",
      "program": "${workspaceFolder}/client/cmd/main.go"
    }
  ]
}
```

#### Frontend

- Use browser DevTools (F12)
- Check Console for errors
- Use Svelte DevTools extension
- Check Network tab for API calls

### Common Issues

**Issue**: `wails: command not found`
```bash
# Add to PATH
export PATH=$PATH:$(go env GOPATH)/bin
```

**Issue**: Frontend won't build
```bash
# Clear cache and reinstall
cd client/frontend
rm -rf node_modules package-lock.json
npm install
```

**Issue**: Go build fails
```bash
# Clean Go cache
go clean -cache -modcache -i -r
go mod download
```

## Contributing

### Before Submitting PR

1. **Run tests**: `go test ./...`
2. **Format code**: `gofmt -w .`
3. **Lint code**: `golangci-lint run`
4. **Update docs**: Document any new features
5. **Test on multiple platforms** (if possible)

### Commit Message Format

```
type(scope): subject

body

footer
```

Types:
- `feat`: New feature
- `fix`: Bug fix
- `docs`: Documentation
- `style`: Formatting
- `refactor`: Code restructuring
- `test`: Adding tests
- `chore`: Maintenance

Example:
```
feat(client): add split tunneling support

Implement split tunneling to allow routing specific applications
through VPN while others use direct connection.

Closes #123
```

### Pull Request Process

1. Fork the repository
2. Create feature branch: `git checkout -b feat/amazing-feature`
3. Commit changes: `git commit -m 'feat: add amazing feature'`
4. Push to branch: `git push origin feat/amazing-feature`
5. Open Pull Request

## Release Process

### Version Bump

```bash
# Update version in:
# - client/wails.json
# - client/go.mod
# - README.md

git tag -a v1.0.0 -m "Release v1.0.0"
git push origin v1.0.0
```

### Building Releases

```bash
cd client

# Build all platforms
make build-all

# Binaries in build/bin/
```

### Creating GitHub Release

1. Go to GitHub → Releases → New Release
2. Choose tag version
3. Add release notes
4. Upload binaries:
   - `knight-xhttp-windows-amd64.exe`
   - `knight-xhttp-linux-amd64`
   - `knight-xhttp-darwin-amd64`
   - `knight-xhttp-darwin-arm64`

## Resources

### Documentation
- [Xray Documentation](https://xtls.github.io/)
- [Wails Documentation](https://wails.io/docs/introduction)
- [Svelte Tutorial](https://svelte.dev/tutorial)
- [Go Documentation](https://go.dev/doc/)

### Tools
- [Go Playground](https://go.dev/play/)
- [JSON Formatter](https://jsonformatter.org/)
- [Regex Tester](https://regex101.com/)

### Community
- GitHub Discussions
- Discord Server
- Telegram Group

## License

This project is licensed under the MIT License - see [LICENSE](../LICENSE) file.
