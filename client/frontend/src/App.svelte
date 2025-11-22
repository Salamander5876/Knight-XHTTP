<script>
  import { onMount } from 'svelte';
  import ConnectionPanel from './components/ConnectionPanel.svelte';
  import StatsPanel from './components/StatsPanel.svelte';
  import ProfilesPanel from './components/ProfilesPanel.svelte';
  import SettingsPanel from './components/SettingsPanel.svelte';

  let activeTab = 'connection';
  let isConnected = false;
  let stats = {
    upload_speed: 0,
    download_speed: 0,
    total_upload: 0,
    total_download: 0,
    latency: 0,
    is_connected: false
  };

  const tabs = [
    { id: 'connection', name: 'Connection', icon: '🔌' },
    { id: 'profiles', name: 'Profiles', icon: '📋' },
    { id: 'stats', name: 'Statistics', icon: '📊' },
    { id: 'settings', name: 'Settings', icon: '⚙️' }
  ];

  onMount(() => {
    // Start polling for stats when connected
    const statsInterval = setInterval(async () => {
      if (isConnected) {
        try {
          // Call Go backend to get stats
          // stats = await window.go.core.XrayCore.GetStats();
        } catch (error) {
          console.error('Failed to get stats:', error);
        }
      }
    }, 1000);

    return () => {
      clearInterval(statsInterval);
    };
  });

  function handleConnectionChange(event) {
    isConnected = event.detail.connected;
  }
</script>

<main class="app">
  <header class="app-header">
    <div class="app-title">
      <h1>⚔️ Knight-XHTTP</h1>
      <p class="app-subtitle">Secure VPN Solution</p>
    </div>
    <div class="connection-status" class:connected={isConnected}>
      <span class="status-dot"></span>
      <span>{isConnected ? 'Connected' : 'Disconnected'}</span>
    </div>
  </header>

  <div class="app-content">
    <nav class="sidebar">
      {#each tabs as tab}
        <button
          class="tab-button"
          class:active={activeTab === tab.id}
          on:click={() => activeTab = tab.id}
        >
          <span class="tab-icon">{tab.icon}</span>
          <span class="tab-name">{tab.name}</span>
        </button>
      {/each}
    </nav>

    <div class="main-panel">
      {#if activeTab === 'connection'}
        <ConnectionPanel on:connectionChange={handleConnectionChange} />
      {:else if activeTab === 'profiles'}
        <ProfilesPanel />
      {:else if activeTab === 'stats'}
        <StatsPanel {stats} />
      {:else if activeTab === 'settings'}
        <SettingsPanel />
      {/if}
    </div>
  </div>
</main>

<style>
  .app {
    display: flex;
    flex-direction: column;
    height: 100vh;
    background: linear-gradient(135deg, #1a1a2e 0%, #16213e 100%);
  }

  .app-header {
    display: flex;
    justify-content: space-between;
    align-items: center;
    padding: 1.5rem 2rem;
    background: rgba(255, 255, 255, 0.05);
    border-bottom: 1px solid rgba(255, 255, 255, 0.1);
    backdrop-filter: blur(10px);
  }

  .app-title h1 {
    font-size: 1.8rem;
    font-weight: 700;
    background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
    -webkit-background-clip: text;
    -webkit-text-fill-color: transparent;
    background-clip: text;
    margin: 0;
  }

  .app-subtitle {
    font-size: 0.85rem;
    color: #aaa;
    margin-top: 0.25rem;
  }

  .connection-status {
    display: flex;
    align-items: center;
    gap: 0.5rem;
    padding: 0.5rem 1rem;
    background: rgba(255, 59, 48, 0.2);
    border: 1px solid rgba(255, 59, 48, 0.3);
    border-radius: 20px;
    font-size: 0.9rem;
    font-weight: 500;
    transition: all 0.3s ease;
  }

  .connection-status.connected {
    background: rgba(52, 199, 89, 0.2);
    border-color: rgba(52, 199, 89, 0.3);
  }

  .status-dot {
    width: 8px;
    height: 8px;
    border-radius: 50%;
    background: #ff3b30;
    animation: pulse 2s infinite;
  }

  .connection-status.connected .status-dot {
    background: #34c759;
  }

  @keyframes pulse {
    0%, 100% { opacity: 1; }
    50% { opacity: 0.5; }
  }

  .app-content {
    display: flex;
    flex: 1;
    overflow: hidden;
  }

  .sidebar {
    width: 200px;
    background: rgba(255, 255, 255, 0.03);
    border-right: 1px solid rgba(255, 255, 255, 0.1);
    padding: 1rem 0;
    display: flex;
    flex-direction: column;
    gap: 0.5rem;
  }

  .tab-button {
    display: flex;
    align-items: center;
    gap: 0.75rem;
    padding: 0.875rem 1.5rem;
    background: transparent;
    border: none;
    color: #aaa;
    cursor: pointer;
    transition: all 0.2s ease;
    font-size: 0.95rem;
    font-weight: 500;
    border-left: 3px solid transparent;
  }

  .tab-button:hover {
    background: rgba(255, 255, 255, 0.05);
    color: #fff;
  }

  .tab-button.active {
    background: rgba(102, 126, 234, 0.15);
    color: #667eea;
    border-left-color: #667eea;
  }

  .tab-icon {
    font-size: 1.2rem;
  }

  .main-panel {
    flex: 1;
    overflow-y: auto;
    padding: 2rem;
  }

  /* Scrollbar styling */
  .main-panel::-webkit-scrollbar {
    width: 8px;
  }

  .main-panel::-webkit-scrollbar-track {
    background: rgba(255, 255, 255, 0.05);
  }

  .main-panel::-webkit-scrollbar-thumb {
    background: rgba(255, 255, 255, 0.2);
    border-radius: 4px;
  }

  .main-panel::-webkit-scrollbar-thumb:hover {
    background: rgba(255, 255, 255, 0.3);
  }
</style>
