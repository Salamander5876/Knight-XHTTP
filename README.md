# ⚔️ Knight-XHTTP VPN Solution

> High-performance VPN solution based on VLESS + XHTTP transport for maximum stealth and performance.

[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://opensource.org/licenses/MIT)
[![Go Version](https://img.shields.io/badge/Go-1.21+-00ADD8?logo=go)](https://go.dev/)
[![Xray](https://img.shields.io/badge/Xray-1.8.7+-9cf)](https://github.com/XTLS/Xray-core)

## ✨ Features

### 🚀 Performance
- **VLESS + XHTTP**: Latest Xray protocol with HTTP/2-3 masking
- **Reality Protocol**: TLS 1.3 fingerprint masking for maximum stealth
- **BBR Congestion Control**: Optimized for high-latency networks
- **Zero-RTT**: Fast reconnection with session resumption

### 💻 Client Application
- **Cross-Platform**: Windows, Linux, macOS support
- **Modern GUI**: Beautiful interface built with Wails v2 + Svelte
- **Multiple Profiles**: Manage unlimited server configurations
- **Real-time Statistics**: Monitor speed, latency, and traffic
- **Advanced Routing**: Split tunneling and custom rules

### 🛠️ Server Management
- **One-Click Setup**: Automated installation in under 3 minutes
- **Multi-User**: Easy user management with UUID generation
- **Auto Updates**: Keep Xray-core up to date
- **Monitoring**: Built-in health checks and logging

## 📥 Quick Start

### 5-Minute Setup

**Step 1: Install Server on VPS**
```bash
ssh root@YOUR_VPS_IP
# English version:
wget -O install.sh https://raw.githubusercontent.com/Salamander5876/Knight-XHTTP/main/server/scripts/install.sh
# Russian version (Русская версия):
wget -O install.sh https://raw.githubusercontent.com/Salamander5876/Knight-XHTTP/main/server/scripts/install-ru.sh
chmod +x install.sh
sudo ./install.sh
```

**Step 2: Choose Your Client**

**Option A: AmneziaVPN (Recommended - Easy Setup!)**
- ✅ Free & Open Source
- ✅ Supports VLESS + XHTTP + Reality
- ✅ Available for ALL platforms (Windows, macOS, Linux, Android, iOS)
- ✅ Russian language support
- Download: https://amnezia.org/en/downloads

**Option B: Knight-XHTTP Client (In Development)**
- [Windows](https://github.com/Salamander5876/Knight-XHTTP/releases/latest/download/knight-xhttp-windows.exe)
- [Linux](https://github.com/Salamander5876/Knight-XHTTP/releases/latest/download/knight-xhttp-linux)
- [macOS (Intel)](https://github.com/Salamander5876/Knight-XHTTP/releases/latest/download/knight-xhttp-darwin-amd64)
- [macOS (Apple Silicon)](https://github.com/Salamander5876/Knight-XHTTP/releases/latest/download/knight-xhttp-darwin-arm64)

**Step 3: Connect**
1. Install AmneziaVPN or Knight-XHTTP client
2. Import connection string/QR code from server
3. Click "Connect"
4. Enjoy secure browsing! 🎉

**See [QUICKSTART.md](QUICKSTART.md) or [БЫСТРЫЙ-СТАРТ.md](БЫСТРЫЙ-СТАРТ.md) (Russian) for detailed instructions.**

## 📚 Documentation

### User Guides
- 📖 [Quick Start Guide](QUICKSTART.md) - Get started in 5 minutes
- 🖥️ [Server Installation](docs/server-installation.md) - Complete server setup
- 💻 [Client Guide](docs/client-guide.md) - Using the desktop client
- 🔧 [Troubleshooting](docs/troubleshooting.md) - Common issues and solutions

### Developer Guides
- 👨‍💻 [Development Guide](DEVELOPMENT.md) - Contributing and development
- 🚀 [Deployment Guide](DEPLOYMENT-GUIDE.md) - Production deployment
- 📋 [Project Summary](PROJECT_SUMMARY.md) - Testing and implementation details

## 🏗️ Project Structure

```
Knight-XHTTP/
├── server/                      # Server-side components
│   ├── scripts/
│   │   ├── install.sh          # Automated installation
│   │   ├── manage.sh           # Server management
│   │   └── uninstall.sh        # Clean uninstallation
│   └── utils/
│       └── monitor.sh          # Health monitoring
│
├── client/                      # Desktop client
│   ├── internal/
│   │   ├── core/               # Xray-core integration
│   │   └── config/             # Configuration management
│   ├── frontend/               # Svelte UI
│   │   ├── src/
│   │   │   ├── App.svelte
│   │   │   └── components/
│   │   └── package.json
│   ├── main.go                 # Application entry point
│   └── wails.json             # Wails configuration
│
└── docs/                       # Documentation
```

## 🎯 Use Cases

✅ **Privacy Protection**: Browse anonymously with encrypted traffic
✅ **Censorship Bypass**: Access restricted content worldwide
✅ **Remote Work**: Secure connection to corporate resources
✅ **Content Streaming**: Watch geo-restricted content
✅ **Gaming**: Reduce latency with optimized routing

## 🔒 Security Features

- **TLS 1.3 Encryption**: Industry-standard encryption
- **Reality Protocol**: Advanced traffic obfuscation
- **Perfect Forward Secrecy**: Keys rotation for maximum security
- **No Logs**: Zero-knowledge architecture
- **Kill Switch**: Block traffic if VPN disconnects
- **DNS Protection**: Prevent DNS leaks

## 💡 Why Knight-XHTTP?

| Feature | Knight-XHTTP | Traditional VPN |
|---------|--------------|-----------------|
| Speed | ⚡ Fast (BBR optimized) | 🐌 Slow |
| Stealth | 🥷 Invisible (Reality) | 👀 Detectable |
| Setup | ⚙️ 3 minutes | 🔧 Complex |
| Cost | 💵 $5/month VPS | 💰 $10-15/month |
| Privacy | 🔒 Self-hosted | ❓ Trust provider |
| Censorship Resistance | 🛡️ Excellent | ⚠️ Variable |

## 🛠️ Requirements

### Server (VPS)
- **OS**: Ubuntu 20.04+ or Debian 11+
- **CPU**: 1 vCPU minimum
- **RAM**: 512MB minimum (1GB recommended)
- **Disk**: 10GB SSD
- **Network**: 100Mbps+ bandwidth

### Client
- **Windows**: Windows 10/11 x64
- **Linux**: Ubuntu 20.04+, Fedora 34+
- **macOS**: macOS 10.15+
- **RAM**: 256MB free memory
- **Disk**: 100MB for installation

## 🤝 Contributing

We welcome contributions! Please see [DEVELOPMENT.md](DEVELOPMENT.md) for details.

1. Fork the repository
2. Create your feature branch: `git checkout -b feat/amazing-feature`
3. Commit your changes: `git commit -m 'feat: add amazing feature'`
4. Push to the branch: `git push origin feat/amazing-feature`
5. Open a Pull Request

## 📊 Roadmap

- [x] Server automated installation
- [x] Desktop client (Windows, Linux, macOS)
- [x] Multiple profiles management
- [x] Real-time statistics
- [ ] Auto-update mechanism
- [ ] Mobile apps (iOS, Android)
- [ ] Web dashboard
- [ ] Multi-protocol support
- [ ] Traffic obfuscation plugins

## 📝 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## 🙏 Acknowledgments

Built with:
- [Xray-core](https://github.com/XTLS/Xray-core) - Core VPN engine
- [Wails](https://wails.io/) - Desktop application framework
- [Svelte](https://svelte.dev/) - Frontend framework

## 📞 Support

- 📖 **Documentation**: [Read the docs](docs/)
- 🐛 **Bug Reports**: [GitHub Issues](https://github.com/Salamander5876/Knight-XHTTP/issues)
- 💬 **Discussions**: [GitHub Discussions](https://github.com/Salamander5876/Knight-XHTTP/discussions)

## ⚠️ Disclaimer

This tool is for educational and legitimate privacy purposes only. Users are responsible for complying with local laws and regulations. The developers do not condone illegal activities.

---

**Made with ❤️ for internet freedom**

[⬆ Back to top](#️-knight-xhttp-vpn-solution)
