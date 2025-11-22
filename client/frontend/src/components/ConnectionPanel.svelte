<script>
  import { createEventDispatcher } from 'svelte';

  const dispatch = createEventDispatcher();

  let isConnected = false;
  let isConnecting = false;
  let selectedProfile = null;
  let profiles = [];
  let connectionError = null;

  async function loadProfiles() {
    try {
      // Call Go backend to get profiles
      // profiles = await window.go.config.Manager.ListProfiles();
      profiles = [
        { name: 'Server 1', server: '1.2.3.4', server_port: 443 },
        { name: 'Server 2', server: '5.6.7.8', server_port: 443 }
      ];
      if (profiles.length > 0) {
        selectedProfile = profiles[0].name;
      }
    } catch (error) {
      console.error('Failed to load profiles:', error);
    }
  }

  async function toggleConnection() {
    if (isConnected) {
      await disconnect();
    } else {
      await connect();
    }
  }

  async function connect() {
    if (!selectedProfile) {
      connectionError = 'Please select a profile';
      return;
    }

    isConnecting = true;
    connectionError = null;

    try {
      // Call Go backend to start connection
      // await window.go.core.XrayCore.Start(selectedProfile);

      // Simulate connection delay
      await new Promise(resolve => setTimeout(resolve, 1500));

      isConnected = true;
      dispatch('connectionChange', { connected: true });
    } catch (error) {
      connectionError = error.message || 'Connection failed';
      console.error('Connection failed:', error);
    } finally {
      isConnecting = false;
    }
  }

  async function disconnect() {
    isConnecting = true;
    connectionError = null;

    try {
      // Call Go backend to stop connection
      // await window.go.core.XrayCore.Stop();

      // Simulate disconnection delay
      await new Promise(resolve => setTimeout(resolve, 500));

      isConnected = false;
      dispatch('connectionChange', { connected: false });
    } catch (error) {
      connectionError = error.message || 'Disconnection failed';
      console.error('Disconnection failed:', error);
    } finally {
      isConnecting = false;
    }
  }

  // Load profiles on mount
  loadProfiles();
</script>

<div class="connection-panel">
  <div class="panel-header">
    <h2>Connection</h2>
    <p>Connect to your VPN server</p>
  </div>

  <div class="connection-card">
    <div class="profile-selector">
      <label for="profile">Select Profile:</label>
      <select id="profile" bind:value={selectedProfile} disabled={isConnected}>
        {#each profiles as profile}
          <option value={profile.name}>{profile.name}</option>
        {/each}
      </select>
    </div>

    {#if selectedProfile}
      <div class="profile-info">
        {#each profiles as profile}
          {#if profile.name === selectedProfile}
            <div class="info-item">
              <span class="info-label">Server:</span>
              <span class="info-value">{profile.server}</span>
            </div>
            <div class="info-item">
              <span class="info-label">Port:</span>
              <span class="info-value">{profile.server_port}</span>
            </div>
          {/if}
        {/each}
      </div>
    {/if}

    <button
      class="connect-button"
      class:connected={isConnected}
      class:connecting={isConnecting}
      on:click={toggleConnection}
      disabled={isConnecting || !selectedProfile}
    >
      {#if isConnecting}
        <span class="spinner"></span>
        {isConnected ? 'Disconnecting...' : 'Connecting...'}
      {:else}
        {isConnected ? '🔓 Disconnect' : '🔒 Connect'}
      {/if}
    </button>

    {#if connectionError}
      <div class="error-message">
        ⚠️ {connectionError}
      </div>
    {/if}

    {#if isConnected}
      <div class="success-message">
        ✅ Successfully connected to {selectedProfile}
      </div>
    {/if}
  </div>

  <div class="quick-actions">
    <h3>Quick Actions</h3>
    <div class="actions-grid">
      <button class="action-button">
        📥 Import Config
      </button>
      <button class="action-button">
        ➕ Add Profile
      </button>
      <button class="action-button">
        📊 View Logs
      </button>
      <button class="action-button">
        🔄 Refresh
      </button>
    </div>
  </div>
</div>

<style>
  .connection-panel {
    max-width: 600px;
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

  .connection-card {
    background: rgba(255, 255, 255, 0.05);
    border: 1px solid rgba(255, 255, 255, 0.1);
    border-radius: 16px;
    padding: 2rem;
    margin-bottom: 2rem;
  }

  .profile-selector {
    margin-bottom: 1.5rem;
  }

  .profile-selector label {
    display: block;
    margin-bottom: 0.5rem;
    font-weight: 500;
    color: #ccc;
  }

  .profile-selector select {
    width: 100%;
    padding: 0.75rem 1rem;
    background: rgba(255, 255, 255, 0.08);
    border: 1px solid rgba(255, 255, 255, 0.2);
    border-radius: 8px;
    color: #fff;
    font-size: 1rem;
    cursor: pointer;
    transition: all 0.2s ease;
  }

  .profile-selector select:hover:not(:disabled) {
    background: rgba(255, 255, 255, 0.12);
    border-color: rgba(102, 126, 234, 0.5);
  }

  .profile-selector select:disabled {
    opacity: 0.5;
    cursor: not-allowed;
  }

  .profile-info {
    background: rgba(0, 0, 0, 0.2);
    border-radius: 8px;
    padding: 1rem;
    margin-bottom: 1.5rem;
  }

  .info-item {
    display: flex;
    justify-content: space-between;
    padding: 0.5rem 0;
  }

  .info-item:not(:last-child) {
    border-bottom: 1px solid rgba(255, 255, 255, 0.05);
  }

  .info-label {
    color: #aaa;
    font-size: 0.9rem;
  }

  .info-value {
    color: #fff;
    font-weight: 500;
    font-family: 'Courier New', monospace;
  }

  .connect-button {
    width: 100%;
    padding: 1rem 2rem;
    font-size: 1.1rem;
    font-weight: 600;
    border: none;
    border-radius: 12px;
    cursor: pointer;
    transition: all 0.3s ease;
    background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
    color: white;
    display: flex;
    align-items: center;
    justify-content: center;
    gap: 0.5rem;
  }

  .connect-button:hover:not(:disabled) {
    transform: translateY(-2px);
    box-shadow: 0 8px 20px rgba(102, 126, 234, 0.4);
  }

  .connect-button:active:not(:disabled) {
    transform: translateY(0);
  }

  .connect-button:disabled {
    opacity: 0.6;
    cursor: not-allowed;
  }

  .connect-button.connected {
    background: linear-gradient(135deg, #f093fb 0%, #f5576c 100%);
  }

  .connect-button.connecting {
    background: linear-gradient(135deg, #fa709a 0%, #fee140 100%);
  }

  .spinner {
    width: 16px;
    height: 16px;
    border: 2px solid rgba(255, 255, 255, 0.3);
    border-top-color: white;
    border-radius: 50%;
    animation: spin 0.8s linear infinite;
  }

  @keyframes spin {
    to { transform: rotate(360deg); }
  }

  .error-message {
    margin-top: 1rem;
    padding: 0.75rem 1rem;
    background: rgba(255, 59, 48, 0.2);
    border: 1px solid rgba(255, 59, 48, 0.3);
    border-radius: 8px;
    color: #ff6b6b;
    font-size: 0.9rem;
  }

  .success-message {
    margin-top: 1rem;
    padding: 0.75rem 1rem;
    background: rgba(52, 199, 89, 0.2);
    border: 1px solid rgba(52, 199, 89, 0.3);
    border-radius: 8px;
    color: #51cf66;
    font-size: 0.9rem;
  }

  .quick-actions {
    margin-top: 2rem;
  }

  .quick-actions h3 {
    font-size: 1.2rem;
    margin-bottom: 1rem;
    color: #ccc;
  }

  .actions-grid {
    display: grid;
    grid-template-columns: repeat(2, 1fr);
    gap: 1rem;
  }

  .action-button {
    padding: 1rem;
    background: rgba(255, 255, 255, 0.05);
    border: 1px solid rgba(255, 255, 255, 0.1);
    border-radius: 12px;
    color: #fff;
    font-size: 0.95rem;
    cursor: pointer;
    transition: all 0.2s ease;
  }

  .action-button:hover {
    background: rgba(255, 255, 255, 0.1);
    border-color: rgba(102, 126, 234, 0.5);
    transform: translateY(-2px);
  }
</style>
