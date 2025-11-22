package core

import (
	"context"
	"encoding/json"
	"fmt"
	"os"
	"os/exec"
	"path/filepath"
	"runtime"
	"sync"
	"time"
)

// XrayCore manages the Xray-core process
type XrayCore struct {
	cmd           *exec.Cmd
	cancel        context.CancelFunc
	isRunning     bool
	mu            sync.RWMutex
	statsCollector *StatsCollector
}

// ConnectionConfig represents a VPN connection configuration
type ConnectionConfig struct {
	Name       string            `json:"name"`
	Server     string            `json:"server"`
	ServerPort int               `json:"server_port"`
	UUID       string            `json:"uuid"`
	Protocol   string            `json:"protocol"`
	Network    string            `json:"network"`
	Security   string            `json:"security"`
	Reality    *RealitySettings  `json:"reality,omitempty"`
	XHTTP      *XHTTPSettings    `json:"xhttp,omitempty"`
}

// RealitySettings for Reality protocol
type RealitySettings struct {
	PublicKey   string `json:"public_key"`
	ShortID     string `json:"short_id"`
	ServerName  string `json:"server_name"`
	Fingerprint string `json:"fingerprint"`
}

// XHTTPSettings for XHTTP transport
type XHTTPSettings struct {
	Mode string `json:"mode"`
	Host string `json:"host"`
	Path string `json:"path"`
}

// XrayConfig is the full Xray configuration
type XrayConfig struct {
	Log       LogConfig       `json:"log"`
	Inbounds  []InboundConfig `json:"inbounds"`
	Outbounds []OutboundConfig `json:"outbounds"`
	Routing   RoutingConfig   `json:"routing,omitempty"`
}

type LogConfig struct {
	LogLevel string `json:"loglevel"`
}

type InboundConfig struct {
	Tag      string                 `json:"tag"`
	Port     int                    `json:"port"`
	Listen   string                 `json:"listen"`
	Protocol string                 `json:"protocol"`
	Settings map[string]interface{} `json:"settings"`
}

type OutboundConfig struct {
	Tag            string                 `json:"tag"`
	Protocol       string                 `json:"protocol"`
	Settings       map[string]interface{} `json:"settings,omitempty"`
	StreamSettings *StreamSettings        `json:"streamSettings,omitempty"`
}

type StreamSettings struct {
	Network         string                 `json:"network"`
	Security        string                 `json:"security"`
	RealitySettings map[string]interface{} `json:"realitySettings,omitempty"`
	XHTTPSettings   map[string]interface{} `json:"xhttpSettings,omitempty"`
}

type RoutingConfig struct {
	DomainStrategy string        `json:"domainStrategy"`
	Rules          []RoutingRule `json:"rules"`
}

type RoutingRule struct {
	Type        string   `json:"type"`
	OutboundTag string   `json:"outboundTag"`
	Domain      []string `json:"domain,omitempty"`
	IP          []string `json:"ip,omitempty"`
}

// NewXrayCore creates a new XrayCore instance
func NewXrayCore() *XrayCore {
	return &XrayCore{
		statsCollector: NewStatsCollector(),
	}
}

// Start starts the Xray process with the given configuration
func (x *XrayCore) Start(config *ConnectionConfig) error {
	x.mu.Lock()
	defer x.mu.Unlock()

	if x.isRunning {
		return fmt.Errorf("xray is already running")
	}

	// Generate Xray configuration
	xrayConfig, err := x.generateXrayConfig(config)
	if err != nil {
		return fmt.Errorf("failed to generate config: %w", err)
	}

	// Save config to temporary file
	configPath, err := x.saveConfig(xrayConfig)
	if err != nil {
		return fmt.Errorf("failed to save config: %w", err)
	}

	// Get Xray executable path
	xrayPath, err := x.getXrayPath()
	if err != nil {
		return fmt.Errorf("failed to find xray executable: %w", err)
	}

	// Create context with cancellation
	ctx, cancel := context.WithCancel(context.Background())
	x.cancel = cancel

	// Start Xray process
	x.cmd = exec.CommandContext(ctx, xrayPath, "run", "-c", configPath)
	x.cmd.Stdout = os.Stdout
	x.cmd.Stderr = os.Stderr

	if err := x.cmd.Start(); err != nil {
		cancel()
		return fmt.Errorf("failed to start xray: %w", err)
	}

	x.isRunning = true

	// Start stats collection
	go x.statsCollector.Start()

	// Monitor process
	go func() {
		x.cmd.Wait()
		x.mu.Lock()
		x.isRunning = false
		x.mu.Unlock()
	}()

	return nil
}

// Stop stops the Xray process
func (x *XrayCore) Stop() error {
	x.mu.Lock()
	defer x.mu.Unlock()

	if !x.isRunning {
		return fmt.Errorf("xray is not running")
	}

	if x.cancel != nil {
		x.cancel()
	}

	x.statsCollector.Stop()

	// Wait for process to exit
	if x.cmd != nil && x.cmd.Process != nil {
		x.cmd.Process.Kill()
		x.cmd.Wait()
	}

	x.isRunning = false
	return nil
}

// IsRunning checks if Xray is currently running
func (x *XrayCore) IsRunning() bool {
	x.mu.RLock()
	defer x.mu.RUnlock()
	return x.isRunning
}

// GetStats returns current connection statistics
func (x *XrayCore) GetStats() *Stats {
	return x.statsCollector.GetStats()
}

// generateXrayConfig creates Xray configuration from connection config
func (x *XrayCore) generateXrayConfig(config *ConnectionConfig) (*XrayConfig, error) {
	xrayConfig := &XrayConfig{
		Log: LogConfig{
			LogLevel: "warning",
		},
		Inbounds: []InboundConfig{
			{
				Tag:      "socks",
				Port:     10808,
				Listen:   "127.0.0.1",
				Protocol: "socks",
				Settings: map[string]interface{}{
					"auth": "noauth",
					"udp":  true,
				},
			},
			{
				Tag:      "http",
				Port:     10809,
				Listen:   "127.0.0.1",
				Protocol: "http",
				Settings: map[string]interface{}{},
			},
		},
		Outbounds: []OutboundConfig{},
	}

	// Build outbound configuration
	outbound := OutboundConfig{
		Tag:      "proxy",
		Protocol: config.Protocol,
		Settings: map[string]interface{}{
			"vnext": []map[string]interface{}{
				{
					"address": config.Server,
					"port":    config.ServerPort,
					"users": []map[string]interface{}{
						{
							"id":         config.UUID,
							"encryption": "none",
							"flow":       "",
						},
					},
				},
			},
		},
	}

	// Add stream settings
	streamSettings := &StreamSettings{
		Network:  config.Network,
		Security: config.Security,
	}

	// Reality settings
	if config.Reality != nil {
		streamSettings.RealitySettings = map[string]interface{}{
			"show":        false,
			"fingerprint": config.Reality.Fingerprint,
			"serverName":  config.Reality.ServerName,
			"publicKey":   config.Reality.PublicKey,
			"shortId":     config.Reality.ShortID,
		}
	}

	// XHTTP settings
	if config.XHTTP != nil {
		streamSettings.XHTTPSettings = map[string]interface{}{
			"mode": config.XHTTP.Mode,
			"host": config.XHTTP.Host,
			"path": config.XHTTP.Path,
		}
	}

	outbound.StreamSettings = streamSettings
	xrayConfig.Outbounds = append(xrayConfig.Outbounds, outbound)

	// Add direct and block outbounds
	xrayConfig.Outbounds = append(xrayConfig.Outbounds,
		OutboundConfig{
			Tag:      "direct",
			Protocol: "freedom",
		},
		OutboundConfig{
			Tag:      "block",
			Protocol: "blackhole",
		},
	)

	// Add routing
	xrayConfig.Routing = RoutingConfig{
		DomainStrategy: "IPIfNonMatch",
		Rules: []RoutingRule{
			{
				Type:        "field",
				OutboundTag: "direct",
				Domain:      []string{"geosite:cn"},
			},
			{
				Type:        "field",
				OutboundTag: "direct",
				IP:          []string{"geoip:cn", "geoip:private"},
			},
		},
	}

	return xrayConfig, nil
}

// saveConfig saves Xray configuration to a file
func (x *XrayCore) saveConfig(config *XrayConfig) (string, error) {
	configData, err := json.MarshalIndent(config, "", "  ")
	if err != nil {
		return "", err
	}

	configDir := x.getConfigDir()
	if err := os.MkdirAll(configDir, 0755); err != nil {
		return "", err
	}

	configPath := filepath.Join(configDir, "config.json")
	if err := os.WriteFile(configPath, configData, 0644); err != nil {
		return "", err
	}

	return configPath, nil
}

// getXrayPath returns the path to the Xray executable
func (x *XrayCore) getXrayPath() (string, error) {
	// Try to find bundled Xray binary
	exePath, err := os.Executable()
	if err != nil {
		return "", err
	}

	exeDir := filepath.Dir(exePath)

	var xrayBinary string
	if runtime.GOOS == "windows" {
		xrayBinary = "xray.exe"
	} else {
		xrayBinary = "xray"
	}

	// Check in the same directory as executable
	xrayPath := filepath.Join(exeDir, xrayBinary)
	if _, err := os.Stat(xrayPath); err == nil {
		return xrayPath, nil
	}

	// Check in bin subdirectory
	xrayPath = filepath.Join(exeDir, "bin", xrayBinary)
	if _, err := os.Stat(xrayPath); err == nil {
		return xrayPath, nil
	}

	// Check in PATH
	xrayPath, err = exec.LookPath(xrayBinary)
	if err == nil {
		return xrayPath, nil
	}

	return "", fmt.Errorf("xray executable not found")
}

// getConfigDir returns the configuration directory
func (x *XrayCore) getConfigDir() string {
	homeDir, _ := os.UserHomeDir()
	return filepath.Join(homeDir, ".knight-xhttp")
}

// StatsCollector collects connection statistics
type StatsCollector struct {
	stats     *Stats
	mu        sync.RWMutex
	stopChan  chan struct{}
	isRunning bool
}

// Stats represents connection statistics
type Stats struct {
	UploadSpeed   uint64    `json:"upload_speed"`   // bytes per second
	DownloadSpeed uint64    `json:"download_speed"` // bytes per second
	TotalUpload   uint64    `json:"total_upload"`   // total bytes
	TotalDownload uint64    `json:"total_download"` // total bytes
	Latency       int64     `json:"latency"`        // milliseconds
	ConnectedAt   time.Time `json:"connected_at"`
	IsConnected   bool      `json:"is_connected"`
}

// NewStatsCollector creates a new stats collector
func NewStatsCollector() *StatsCollector {
	return &StatsCollector{
		stats: &Stats{},
		stopChan: make(chan struct{}),
	}
}

// Start starts collecting statistics
func (s *StatsCollector) Start() {
	s.mu.Lock()
	if s.isRunning {
		s.mu.Unlock()
		return
	}
	s.isRunning = true
	s.stats.ConnectedAt = time.Now()
	s.stats.IsConnected = true
	s.mu.Unlock()

	ticker := time.NewTicker(1 * time.Second)
	defer ticker.Stop()

	for {
		select {
		case <-ticker.C:
			s.updateStats()
		case <-s.stopChan:
			return
		}
	}
}

// Stop stops collecting statistics
func (s *StatsCollector) Stop() {
	s.mu.Lock()
	defer s.mu.Unlock()

	if !s.isRunning {
		return
	}

	close(s.stopChan)
	s.isRunning = false
	s.stats.IsConnected = false
}

// GetStats returns current statistics
func (s *StatsCollector) GetStats() *Stats {
	s.mu.RLock()
	defer s.mu.RUnlock()

	// Return a copy
	statsCopy := *s.stats
	return &statsCopy
}

// updateStats updates statistics (placeholder - needs actual implementation)
func (s *StatsCollector) updateStats() {
	s.mu.Lock()
	defer s.mu.Unlock()

	// TODO: Implement actual stats collection from Xray API
	// This is a placeholder that simulates some data
	s.stats.TotalUpload += s.stats.UploadSpeed
	s.stats.TotalDownload += s.stats.DownloadSpeed
}
