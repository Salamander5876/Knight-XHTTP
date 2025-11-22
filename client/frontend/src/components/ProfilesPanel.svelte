<script>
  let profiles = [
    { name: 'US Server', server: '1.2.3.4', server_port: 443, protocol: 'VLESS+XHTTP' },
    { name: 'EU Server', server: '5.6.7.8', server_port: 443, protocol: 'VLESS+XHTTP' }
  ];

  let showAddModal = false;
  let newProfileData = '';

  function addProfile() {
    showAddModal = true;
  }

  function closeModal() {
    showAddModal = false;
    newProfileData = '';
  }

  async function importProfile() {
    // TODO: Call Go backend to import profile
    console.log('Importing profile:', newProfileData);
    closeModal();
  }

  function deleteProfile(name) {
    if (confirm(`Delete profile "${name}"?`)) {
      profiles = profiles.filter(p => p.name !== name);
    }
  }
</script>

<div class="profiles-panel">
  <div class="panel-header">
    <div>
      <h2>Profiles</h2>
      <p>Manage your VPN server connections</p>
    </div>
    <button class="add-button" on:click={addProfile}>
      ➕ Add Profile
    </button>
  </div>

  <div class="profiles-list">
    {#each profiles as profile}
      <div class="profile-card">
        <div class="profile-header">
          <h3>{profile.name}</h3>
          <button class="delete-btn" on:click={() => deleteProfile(profile.name)}>
            🗑️
          </button>
        </div>
        <div class="profile-details">
          <div class="detail-item">
            <span class="detail-label">Server:</span>
            <span class="detail-value">{profile.server}:{profile.server_port}</span>
          </div>
          <div class="detail-item">
            <span class="detail-label">Protocol:</span>
            <span class="detail-value">{profile.protocol}</span>
          </div>
        </div>
        <div class="profile-actions">
          <button class="action-btn">✏️ Edit</button>
          <button class="action-btn">📋 Copy</button>
          <button class="action-btn">📤 Export</button>
        </div>
      </div>
    {/each}
  </div>
</div>

{#if showAddModal}
  <div class="modal-overlay" on:click={closeModal}>
    <div class="modal" on:click|stopPropagation>
      <h3>Add New Profile</h3>
      <p>Import configuration from connection string or JSON</p>
      <textarea
        bind:value={newProfileData}
        placeholder="Paste vless:// connection string or JSON configuration..."
        rows="10"
      ></textarea>
      <div class="modal-actions">
        <button class="cancel-btn" on:click={closeModal}>Cancel</button>
        <button class="import-btn" on:click={importProfile}>Import</button>
      </div>
    </div>
  </div>
{/if}

<style>
  .profiles-panel {
    max-width: 900px;
    margin: 0 auto;
  }

  .panel-header {
    display: flex;
    justify-content: space-between;
    align-items: flex-start;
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

  .add-button {
    padding: 0.75rem 1.5rem;
    background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
    border: none;
    border-radius: 10px;
    color: white;
    font-weight: 600;
    cursor: pointer;
    transition: all 0.2s ease;
  }

  .add-button:hover {
    transform: translateY(-2px);
    box-shadow: 0 8px 20px rgba(102, 126, 234, 0.4);
  }

  .profiles-list {
    display: grid;
    gap: 1.5rem;
  }

  .profile-card {
    background: rgba(255, 255, 255, 0.05);
    border: 1px solid rgba(255, 255, 255, 0.1);
    border-radius: 16px;
    padding: 1.5rem;
    transition: all 0.3s ease;
  }

  .profile-card:hover {
    background: rgba(255, 255, 255, 0.08);
    transform: translateX(4px);
  }

  .profile-header {
    display: flex;
    justify-content: space-between;
    align-items: center;
    margin-bottom: 1rem;
  }

  .profile-header h3 {
    font-size: 1.3rem;
    color: #fff;
  }

  .delete-btn {
    background: none;
    border: none;
    font-size: 1.2rem;
    cursor: pointer;
    opacity: 0.6;
    transition: opacity 0.2s;
  }

  .delete-btn:hover {
    opacity: 1;
  }

  .profile-details {
    background: rgba(0, 0, 0, 0.2);
    border-radius: 8px;
    padding: 1rem;
    margin-bottom: 1rem;
  }

  .detail-item {
    display: flex;
    justify-content: space-between;
    padding: 0.5rem 0;
  }

  .detail-item:not(:last-child) {
    border-bottom: 1px solid rgba(255, 255, 255, 0.05);
  }

  .detail-label {
    color: #aaa;
    font-size: 0.9rem;
  }

  .detail-value {
    color: #fff;
    font-weight: 500;
    font-family: 'Courier New', monospace;
  }

  .profile-actions {
    display: flex;
    gap: 0.75rem;
  }

  .action-btn {
    flex: 1;
    padding: 0.6rem;
    background: rgba(255, 255, 255, 0.08);
    border: 1px solid rgba(255, 255, 255, 0.1);
    border-radius: 8px;
    color: #fff;
    font-size: 0.85rem;
    cursor: pointer;
    transition: all 0.2s ease;
  }

  .action-btn:hover {
    background: rgba(255, 255, 255, 0.15);
    border-color: rgba(102, 126, 234, 0.5);
  }

  .modal-overlay {
    position: fixed;
    top: 0;
    left: 0;
    right: 0;
    bottom: 0;
    background: rgba(0, 0, 0, 0.7);
    display: flex;
    align-items: center;
    justify-content: center;
    z-index: 1000;
  }

  .modal {
    background: #1a1a2e;
    border: 1px solid rgba(255, 255, 255, 0.2);
    border-radius: 16px;
    padding: 2rem;
    width: 90%;
    max-width: 600px;
  }

  .modal h3 {
    font-size: 1.5rem;
    margin-bottom: 0.5rem;
    color: #fff;
  }

  .modal p {
    color: #aaa;
    margin-bottom: 1.5rem;
    font-size: 0.9rem;
  }

  .modal textarea {
    width: 100%;
    padding: 1rem;
    background: rgba(255, 255, 255, 0.08);
    border: 1px solid rgba(255, 255, 255, 0.2);
    border-radius: 8px;
    color: #fff;
    font-family: 'Courier New', monospace;
    font-size: 0.9rem;
    resize: vertical;
    margin-bottom: 1.5rem;
  }

  .modal textarea:focus {
    outline: none;
    border-color: rgba(102, 126, 234, 0.5);
  }

  .modal-actions {
    display: flex;
    gap: 1rem;
    justify-content: flex-end;
  }

  .cancel-btn, .import-btn {
    padding: 0.75rem 1.5rem;
    border: none;
    border-radius: 8px;
    font-weight: 600;
    cursor: pointer;
    transition: all 0.2s ease;
  }

  .cancel-btn {
    background: rgba(255, 255, 255, 0.1);
    color: #fff;
  }

  .cancel-btn:hover {
    background: rgba(255, 255, 255, 0.15);
  }

  .import-btn {
    background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
    color: white;
  }

  .import-btn:hover {
    transform: translateY(-2px);
    box-shadow: 0 4px 12px rgba(102, 126, 234, 0.4);
  }
</style>
