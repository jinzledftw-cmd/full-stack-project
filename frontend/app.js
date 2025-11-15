
const API_BASE = 'http://localhost:3000';

// Format date for display
function formatDate(dateString) {
  const date = new Date(dateString);
  return date.toLocaleString('en-IN', {
    year: 'numeric',
    month: 'short',
    day: 'numeric',
    hour: '2-digit',
    minute: '2-digit'
  });
}

// Format currency
function formatCurrency(amount) {
  return new Intl.NumberFormat('en-IN', {
    style: 'currency',
    currency: 'INR',
    maximumFractionDigits: 0
  }).format(amount);
}

// Update status indicator
function updateStatus(connected) {
  const statusEl = document.getElementById('status');
  if (connected) {
    statusEl.textContent = '🟢 Connected';
    statusEl.className = 'status connected';
  } else {
    statusEl.textContent = '🔴 Disconnected';
    statusEl.className = 'status disconnected';
  }
}

// Update statistics
function updateStats(alerts) {
  const total = alerts.length;
  const high = alerts.filter(a => a.severity === 'HIGH').length;
  const medium = alerts.filter(a => a.severity === 'MEDIUM').length;

  document.getElementById('totalAlerts').textContent = total;
  document.getElementById('highAlerts').textContent = high;
  document.getElementById('mediumAlerts').textContent = medium;
}

// Render alerts
function renderAlerts(alerts) {
  const alertsContainer = document.getElementById('alerts');

  if (alerts.length === 0) {
    alertsContainer.innerHTML = `
      <div class="empty-state">
        <div class="empty-state-icon">✅</div>
        <h3>No Fraud Alerts</h3>
        <p>All transactions are clear. Check back later for updates.</p>
      </div>
    `;
    return;
  }

  alertsContainer.innerHTML = alerts.map(alert => `
    <div class="alert-card ${alert.severity.toLowerCase()}">
      <div class="alert-header">
        <div class="alert-type">${alert.type.replace(/_/g, ' ')}</div>
        <div class="alert-severity ${alert.severity}">${alert.severity}</div>
      </div>
      <div class="alert-message">${alert.message}</div>
      <div class="alert-details">
        <div class="alert-detail">
          <div class="alert-detail-label">Account</div>
          <div class="alert-detail-value">${alert.account || 'N/A'}</div>
        </div>
        <div class="alert-detail">
          <div class="alert-detail-label">Amount</div>
          <div class="alert-detail-value">${formatCurrency(alert.amount || 0)}</div>
        </div>
        <div class="alert-detail">
          <div class="alert-detail-label">Location</div>
          <div class="alert-detail-value">${alert.location || 'N/A'}</div>
        </div>
        <div class="alert-detail">
          <div class="alert-detail-label">Time</div>
          <div class="alert-detail-value">${formatDate(alert.timestamp)}</div>
        </div>
        ${alert.rule ? `
        <div class="alert-detail">
          <div class="alert-detail-label">Rule</div>
          <div class="alert-detail-value">${alert.rule}</div>
        </div>
        ` : ''}
      </div>
    </div>
  `).join('');
}

// Load alerts from API
async function loadAlerts() {
  const statusEl = document.getElementById('status');
  statusEl.textContent = '⏳ Loading...';
  statusEl.className = 'status loading';

  try {
    const response = await fetch(`${API_BASE}/alerts`);
    
    if (!response.ok) {
      throw new Error(`HTTP error! status: ${response.status}`);
    }

    const alerts = await response.json();
    updateStatus(true);
    updateStats(alerts);
    renderAlerts(alerts);
  } catch (error) {
    console.error('Error loading alerts:', error);
    updateStatus(false);
    document.getElementById('alerts').innerHTML = `
      <div class="empty-state">
        <div class="empty-state-icon">❌</div>
        <h3>Connection Error</h3>
        <p>Unable to connect to the server. Make sure the backend is running on port 3000.</p>
        <p style="margin-top: 10px; font-size: 12px; color: #999;">Error: ${error.message}</p>
      </div>
    `;
  }
}

// Clear all alerts
async function clearAlerts() {
  if (!confirm('Are you sure you want to clear all alerts? This action cannot be undone.')) {
    return;
  }

  try {
    const response = await fetch(`${API_BASE}/alerts`, {
      method: 'DELETE'
    });
    
    if (!response.ok) {
      throw new Error(`HTTP error! status: ${response.status}`);
    }

    const result = await response.json();
    alert(`Successfully cleared ${result.deletedCount} alert(s)`);
    loadAlerts(); // Refresh the alerts list
  } catch (error) {
    console.error('Error clearing alerts:', error);
    alert('Failed to clear alerts: ' + error.message);
  }
}

// Auto-refresh every 5 seconds
let refreshInterval;

function startAutoRefresh() {
  refreshInterval = setInterval(loadAlerts, 5000);
}

function stopAutoRefresh() {
  if (refreshInterval) {
    clearInterval(refreshInterval);
  }
}

// Initialize on page load
document.addEventListener('DOMContentLoaded', () => {
  loadAlerts();
  startAutoRefresh();
});

// Clean up on page unload
window.addEventListener('beforeunload', () => {
  stopAutoRefresh();
});

// Make functions globally available
window.loadAlerts = loadAlerts;
window.clearAlerts = clearAlerts;
