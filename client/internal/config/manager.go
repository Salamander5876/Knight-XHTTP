package config

import (
	"encoding/json"
	"errors"
	"fmt"
	"os"
	"path/filepath"
	"sync"

	"github.com/knight-xhttp/client/internal/core"
)

// Manager handles configuration storage and retrieval
type Manager struct {
	configDir string
	profiles  []*core.ConnectionConfig
	mu        sync.RWMutex
}

// AppConfig represents the application configuration
type AppConfig struct {
	Profiles        []*core.ConnectionConfig `json:"profiles"`
	CurrentProfile  string                   `json:"current_profile"`
	AutoConnect     bool                     `json:"auto_connect"`
	KillSwitch      bool                     `json:"kill_switch"`
	SplitTunneling  SplitTunnelingConfig     `json:"split_tunneling"`
	DNS             DNSConfig                `json:"dns"`
	SystemProxy     bool                     `json:"system_proxy"`
}

// SplitTunnelingConfig represents split tunneling configuration
type SplitTunnelingConfig struct {
	Enabled bool     `json:"enabled"`
	Apps    []string `json:"apps"`
	Mode    string   `json:"mode"` // "whitelist" or "blacklist"
}

// DNSConfig represents DNS configuration
type DNSConfig struct {
	Servers []string `json:"servers"`
}

// NewManager creates a new configuration manager
func NewManager() (*Manager, error) {
	homeDir, err := os.UserHomeDir()
	if err != nil {
		return nil, err
	}

	configDir := filepath.Join(homeDir, ".knight-xhttp")
	if err := os.MkdirAll(configDir, 0755); err != nil {
		return nil, err
	}

	manager := &Manager{
		configDir: configDir,
		profiles:  make([]*core.ConnectionConfig, 0),
	}

	// Load existing configuration
	if err := manager.Load(); err != nil && !os.IsNotExist(err) {
		return nil, err
	}

	return manager, nil
}

// Load loads the configuration from disk
func (m *Manager) Load() error {
	m.mu.Lock()
	defer m.mu.Unlock()

	configPath := filepath.Join(m.configDir, "config.json")
	data, err := os.ReadFile(configPath)
	if err != nil {
		return err
	}

	var appConfig AppConfig
	if err := json.Unmarshal(data, &appConfig); err != nil {
		return err
	}

	m.profiles = appConfig.Profiles
	return nil
}

// Save saves the configuration to disk
func (m *Manager) Save() error {
	m.mu.RLock()
	defer m.mu.RUnlock()

	appConfig := AppConfig{
		Profiles: m.profiles,
		DNS: DNSConfig{
			Servers: []string{"1.1.1.1", "8.8.8.8"},
		},
	}

	data, err := json.MarshalIndent(appConfig, "", "  ")
	if err != nil {
		return err
	}

	configPath := filepath.Join(m.configDir, "config.json")
	return os.WriteFile(configPath, data, 0644)
}

// AddProfile adds a new connection profile
func (m *Manager) AddProfile(profile *core.ConnectionConfig) error {
	m.mu.Lock()
	defer m.mu.Unlock()

	// Check if profile with same name already exists
	for _, p := range m.profiles {
		if p.Name == profile.Name {
			return errors.New("profile with this name already exists")
		}
	}

	m.profiles = append(m.profiles, profile)
	return m.Save()
}

// RemoveProfile removes a connection profile by name
func (m *Manager) RemoveProfile(name string) error {
	m.mu.Lock()
	defer m.mu.Unlock()

	for i, p := range m.profiles {
		if p.Name == name {
			m.profiles = append(m.profiles[:i], m.profiles[i+1:]...)
			return m.Save()
		}
	}

	return errors.New("profile not found")
}

// GetProfile retrieves a profile by name
func (m *Manager) GetProfile(name string) (*core.ConnectionConfig, error) {
	m.mu.RLock()
	defer m.mu.RUnlock()

	for _, p := range m.profiles {
		if p.Name == name {
			return p, nil
		}
	}

	return nil, errors.New("profile not found")
}

// ListProfiles returns all profiles
func (m *Manager) ListProfiles() []*core.ConnectionConfig {
	m.mu.RLock()
	defer m.mu.RUnlock()

	// Return a copy
	profiles := make([]*core.ConnectionConfig, len(m.profiles))
	copy(profiles, m.profiles)
	return profiles
}

// ImportFromJSON imports a profile from JSON data
func (m *Manager) ImportFromJSON(data []byte) (*core.ConnectionConfig, error) {
	var profile core.ConnectionConfig
	if err := json.Unmarshal(data, &profile); err != nil {
		return nil, err
	}

	if err := m.AddProfile(&profile); err != nil {
		return nil, err
	}

	return &profile, nil
}

// ImportFromConnectionString imports a profile from a connection string
func (m *Manager) ImportFromConnectionString(connStr string) (*core.ConnectionConfig, error) {
	// Parse vless:// connection string
	profile, err := parseVLESSURL(connStr)
	if err != nil {
		return nil, err
	}

	if err := m.AddProfile(profile); err != nil {
		return nil, err
	}

	return profile, nil
}

// ExportToJSON exports a profile to JSON
func (m *Manager) ExportToJSON(name string) ([]byte, error) {
	profile, err := m.GetProfile(name)
	if err != nil {
		return nil, err
	}

	return json.MarshalIndent(profile, "", "  ")
}

// parseVLESSURL parses a vless:// URL into a ConnectionConfig
func parseVLESSURL(url string) (*core.ConnectionConfig, error) {
	// Basic parsing - in production, use a proper URL parser
	if len(url) < 8 || url[:8] != "vless://" {
		return nil, fmt.Errorf("invalid vless URL")
	}

	// TODO: Implement full vless URL parsing
	// This is a placeholder that would need proper implementation
	return nil, fmt.Errorf("vless URL parsing not fully implemented yet")
}
