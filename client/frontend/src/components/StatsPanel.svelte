<script>
  export let stats = {
    upload_speed: 0,
    download_speed: 0,
    total_upload: 0,
    total_download: 0,
    latency: 0,
    is_connected: false
  };

  function formatBytes(bytes) {
    if (bytes === 0) return '0 B';
    const k = 1024;
    const sizes = ['B', 'KB', 'MB', 'GB', 'TB'];
    const i = Math.floor(Math.log(bytes) / Math.log(k));
    return Math.round((bytes / Math.pow(k, i)) * 100) / 100 + ' ' + sizes[i];
  }

  function formatSpeed(bytesPerSecond) {
    return formatBytes(bytesPerSecond) + '/s';
  }
</script>

<div class="stats-panel">
  <div class="panel-header">
    <h2>Statistics</h2>
    <p>Real-time connection metrics</p>
  </div>

  <div class="stats-grid">
    <div class="stat-card upload">
      <div class="stat-icon">⬆️</div>
      <div class="stat-content">
        <h3>Upload Speed</h3>
        <p class="stat-value">{formatSpeed(stats.upload_speed)}</p>
        <p class="stat-label">Total: {formatBytes(stats.total_upload)}</p>
      </div>
    </div>

    <div class="stat-card download">
      <div class="stat-icon">⬇️</div>
      <div class="stat-content">
        <h3>Download Speed</h3>
        <p class="stat-value">{formatSpeed(stats.download_speed)}</p>
        <p class="stat-label">Total: {formatBytes(stats.total_download)}</p>
      </div>
    </div>

    <div class="stat-card latency">
      <div class="stat-icon">⚡</div>
      <div class="stat-content">
        <h3>Latency</h3>
        <p class="stat-value">{stats.latency} ms</p>
        <p class="stat-label">
          {#if stats.latency < 50}
            Excellent
          {:else if stats.latency < 100}
            Good
          {:else if stats.latency < 200}
            Fair
          {:else}
            Poor
          {/if}
        </p>
      </div>
    </div>

    <div class="stat-card status">
      <div class="stat-icon">{stats.is_connected ? '✅' : '❌'}</div>
      <div class="stat-content">
        <h3>Status</h3>
        <p class="stat-value">{stats.is_connected ? 'Connected' : 'Disconnected'}</p>
        <p class="stat-label">
          {#if stats.is_connected}
            Active connection
          {:else}
            No active connection
          {/if}
        </p>
      </div>
    </div>
  </div>

  <div class="chart-section">
    <h3>Traffic Overview</h3>
    <div class="chart-placeholder">
      <p>📈 Real-time traffic chart coming soon</p>
    </div>
  </div>

  <div class="info-section">
    <h3>Connection Information</h3>
    <div class="info-grid">
      <div class="info-item">
        <span class="info-label">Protocol:</span>
        <span class="info-value">VLESS + XHTTP</span>
      </div>
      <div class="info-item">
        <span class="info-label">Encryption:</span>
        <span class="info-value">Reality (TLS 1.3)</span>
      </div>
      <div class="info-item">
        <span class="info-label">Local SOCKS5:</span>
        <span class="info-value">127.0.0.1:10808</span>
      </div>
      <div class="info-item">
        <span class="info-label">Local HTTP:</span>
        <span class="info-value">127.0.0.1:10809</span>
      </div>
    </div>
  </div>
</div>

<style>
  .stats-panel {
    max-width: 1000px;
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

  .stats-grid {
    display: grid;
    grid-template-columns: repeat(auto-fit, minmax(220px, 1fr));
    gap: 1.5rem;
    margin-bottom: 2rem;
  }

  .stat-card {
    background: rgba(255, 255, 255, 0.05);
    border: 1px solid rgba(255, 255, 255, 0.1);
    border-radius: 16px;
    padding: 1.5rem;
    display: flex;
    gap: 1rem;
    transition: all 0.3s ease;
  }

  .stat-card:hover {
    background: rgba(255, 255, 255, 0.08);
    transform: translateY(-4px);
    box-shadow: 0 8px 20px rgba(0, 0, 0, 0.3);
  }

  .stat-card.upload {
    border-left: 3px solid #f093fb;
  }

  .stat-card.download {
    border-left: 3px solid #4facfe;
  }

  .stat-card.latency {
    border-left: 3px solid #43e97b;
  }

  .stat-card.status {
    border-left: 3px solid #fa709a;
  }

  .stat-icon {
    font-size: 2.5rem;
    line-height: 1;
  }

  .stat-content {
    flex: 1;
  }

  .stat-content h3 {
    font-size: 0.9rem;
    color: #aaa;
    margin-bottom: 0.5rem;
    font-weight: 500;
  }

  .stat-value {
    font-size: 1.5rem;
    font-weight: 700;
    color: #fff;
    margin-bottom: 0.25rem;
  }

  .stat-label {
    font-size: 0.85rem;
    color: #888;
  }

  .chart-section {
    background: rgba(255, 255, 255, 0.05);
    border: 1px solid rgba(255, 255, 255, 0.1);
    border-radius: 16px;
    padding: 2rem;
    margin-bottom: 2rem;
  }

  .chart-section h3 {
    font-size: 1.2rem;
    margin-bottom: 1.5rem;
    color: #ccc;
  }

  .chart-placeholder {
    height: 200px;
    display: flex;
    align-items: center;
    justify-content: center;
    background: rgba(0, 0, 0, 0.2);
    border-radius: 12px;
    color: #888;
    font-size: 1rem;
  }

  .info-section {
    background: rgba(255, 255, 255, 0.05);
    border: 1px solid rgba(255, 255, 255, 0.1);
    border-radius: 16px;
    padding: 2rem;
  }

  .info-section h3 {
    font-size: 1.2rem;
    margin-bottom: 1.5rem;
    color: #ccc;
  }

  .info-grid {
    display: grid;
    grid-template-columns: repeat(auto-fit, minmax(250px, 1fr));
    gap: 1rem;
  }

  .info-item {
    display: flex;
    justify-content: space-between;
    padding: 1rem;
    background: rgba(0, 0, 0, 0.2);
    border-radius: 8px;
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
</style>
