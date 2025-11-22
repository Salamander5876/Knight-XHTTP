<script>
  let settings = {
    autoConnect: false,
    killSwitch: true,
    systemProxy: true,
    splitTunneling: false,
    dnsServers: '1.1.1.1, 8.8.8.8'
  };

  function saveSettings() {
    // TODO: Call Go backend to save settings
    console.log('Saving settings:', settings);
    alert('Settings saved successfully!');
  }
</script>

<div class="settings-panel">
  <div class="panel-header">
    <h2>Settings</h2>
    <p>Configure application behavior</p>
  </div>

  <div class="settings-sections">
    <section class="settings-section">
      <h3>🔌 Connection</h3>
      <div class="setting-item">
        <div class="setting-info">
          <h4>Auto-connect on startup</h4>
          <p>Automatically connect to the last used profile when app starts</p>
        </div>
        <label class="toggle">
          <input type="checkbox" bind:checked={settings.autoConnect} />
          <span class="toggle-slider"></span>
        </label>
      </div>

      <div class="setting-item">
        <div class="setting-info">
          <h4>Kill Switch</h4>
          <p>Block all traffic if VPN connection drops</p>
        </div>
        <label class="toggle">
          <input type="checkbox" bind:checked={settings.killSwitch} />
          <span class="toggle-slider"></span>
        </label>
      </div>

      <div class="setting-item">
        <div class="setting-info">
          <h4>System Proxy</h4>
          <p>Configure system-wide proxy settings automatically</p>
        </div>
        <label class="toggle">
          <input type="checkbox" bind:checked={settings.systemProxy} />
          <span class="toggle-slider"></span>
        </label>
      </div>
    </section>

    <section class="settings-section">
      <h3>🌐 Network</h3>
      <div class="setting-item">
        <div class="setting-info">
          <h4>DNS Servers</h4>
          <p>Custom DNS servers (comma-separated)</p>
        </div>
        <input
          type="text"
          bind:value={settings.dnsServers}
          class="text-input"
          placeholder="1.1.1.1, 8.8.8.8"
        />
      </div>

      <div class="setting-item">
        <div class="setting-info">
          <h4>Split Tunneling</h4>
          <p>Route specific apps through VPN only</p>
        </div>
        <label class="toggle">
          <input type="checkbox" bind:checked={settings.splitTunneling} />
          <span class="toggle-slider"></span>
        </label>
      </div>
    </section>

    <section class="settings-section">
      <h3>🔧 Advanced</h3>
      <div class="setting-item">
        <div class="setting-info">
          <h4>Local SOCKS5 Port</h4>
          <p>Port for local SOCKS5 proxy</p>
        </div>
        <input
          type="number"
          value="10808"
          class="text-input"
          placeholder="10808"
        />
      </div>

      <div class="setting-item">
        <div class="setting-info">
          <h4>Local HTTP Port</h4>
          <p>Port for local HTTP proxy</p>
        </div>
        <input
          type="number"
          value="10809"
          class="text-input"
          placeholder="10809"
        />
      </div>
    </section>

    <section class="settings-section">
      <h3>ℹ️ About</h3>
      <div class="about-info">
        <div class="about-item">
          <span class="about-label">Version:</span>
          <span class="about-value">1.0.0</span>
        </div>
        <div class="about-item">
          <span class="about-label">Xray-core:</span>
          <span class="about-value">1.8.7</span>
        </div>
        <div class="about-item">
          <span class="about-label">License:</span>
          <span class="about-value">MIT</span>
        </div>
      </div>
    </section>
  </div>

  <div class="save-section">
    <button class="save-button" on:click={saveSettings}>
      💾 Save Settings
    </button>
  </div>
</div>

<style>
  .settings-panel {
    max-width: 800px;
    margin: 0 auto;
  }

  .panel-header {
    margin-bottom: 2rem;
  }

  .panel-header h2 {
    font-size: 2rem;
    margin-bottom: 0.5rem;
    background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
    -webkit-background-clip: text;
    -webkit-text-fill-color: transparent;
    background-clip: text;
  }

  .panel-header p {
    color: #aaa;
    font-size: 0.95rem;
  }

  .settings-sections {
    display: flex;
    flex-direction: column;
    gap: 2rem;
    margin-bottom: 2rem;
  }

  .settings-section {
    background: rgba(255, 255, 255, 0.05);
    border: 1px solid rgba(255, 255, 255, 0.1);
    border-radius: 16px;
    padding: 1.5rem;
  }

  .settings-section h3 {
    font-size: 1.2rem;
    margin-bottom: 1.5rem;
    color: #fff;
  }

  .setting-item {
    display: flex;
    justify-content: space-between;
    align-items: center;
    padding: 1.25rem 0;
    gap: 2rem;
  }

  .setting-item:not(:last-child) {
    border-bottom: 1px solid rgba(255, 255, 255, 0.05);
  }

  .setting-info {
    flex: 1;
  }

  .setting-info h4 {
    font-size: 1rem;
    color: #fff;
    margin-bottom: 0.25rem;
  }

  .setting-info p {
    font-size: 0.85rem;
    color: #888;
  }

  .toggle {
    position: relative;
    display: inline-block;
    width: 50px;
    height: 26px;
    flex-shrink: 0;
  }

  .toggle input {
    opacity: 0;
    width: 0;
    height: 0;
  }

  .toggle-slider {
    position: absolute;
    cursor: pointer;
    top: 0;
    left: 0;
    right: 0;
    bottom: 0;
    background-color: rgba(255, 255, 255, 0.2);
    transition: 0.3s;
    border-radius: 26px;
  }

  .toggle-slider:before {
    position: absolute;
    content: "";
    height: 18px;
    width: 18px;
    left: 4px;
    bottom: 4px;
    background-color: white;
    transition: 0.3s;
    border-radius: 50%;
  }

  input:checked + .toggle-slider {
    background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
  }

  input:checked + .toggle-slider:before {
    transform: translateX(24px);
  }

  .text-input {
    padding: 0.6rem 1rem;
    background: rgba(255, 255, 255, 0.08);
    border: 1px solid rgba(255, 255, 255, 0.2);
    border-radius: 8px;
    color: #fff;
    font-size: 0.9rem;
    width: 200px;
    transition: all 0.2s ease;
  }

  .text-input:focus {
    outline: none;
    border-color: rgba(102, 126, 234, 0.5);
    background: rgba(255, 255, 255, 0.12);
  }

  .about-info {
    background: rgba(0, 0, 0, 0.2);
    border-radius: 8px;
    padding: 1rem;
  }

  .about-item {
    display: flex;
    justify-content: space-between;
    padding: 0.75rem 0;
  }

  .about-item:not(:last-child) {
    border-bottom: 1px solid rgba(255, 255, 255, 0.05);
  }

  .about-label {
    color: #aaa;
    font-size: 0.9rem;
  }

  .about-value {
    color: #fff;
    font-weight: 500;
    font-family: 'Courier New', monospace;
  }

  .save-section {
    display: flex;
    justify-content: center;
  }

  .save-button {
    padding: 1rem 3rem;
    font-size: 1.1rem;
    font-weight: 600;
    border: none;
    border-radius: 12px;
    cursor: pointer;
    transition: all 0.3s ease;
    background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
    color: white;
  }

  .save-button:hover {
    transform: translateY(-2px);
    box-shadow: 0 8px 20px rgba(102, 126, 234, 0.4);
  }

  .save-button:active {
    transform: translateY(0);
  }
</style>
