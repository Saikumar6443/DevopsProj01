// wwwroot/app.js - CloudOps Management Dashboard

// Relative base API URL (same host origin as ASP.NET Core)
const API_BASE = '';

// In-memory items cache
let currentItems = [];

// ============================================================================
// DOM Elements
// ============================================================================
const hostMachineName = document.getElementById('hostMachineName');
const dbBadge = document.getElementById('dbBadge');
const dbPulse = document.getElementById('dbPulse');
const dbProviderName = document.getElementById('dbProviderName');
const dbStatusDetails = document.getElementById('dbStatusDetails');
const telemetryMemory = document.getElementById('telemetryMemory');
const telemetryOs = document.getElementById('telemetryOs');
const refreshTelemetryBtn = document.getElementById('refreshTelemetryBtn');

// KPI elements
const kpiTotalItems = document.getElementById('kpiTotalItems');
const kpiActiveItems = document.getElementById('kpiActiveItems');
const kpiDbLatency = document.getElementById('kpiDbLatency');
const kpiUptime = document.getElementById('kpiUptime');

// Create Item Form
const createItemForm = document.getElementById('createItemForm');
const itemNameInput = document.getElementById('itemName');
const itemCategoryInput = document.getElementById('itemCategory');
const itemStatusInput = document.getElementById('itemStatus');
const itemDescInput = document.getElementById('itemDescription');
const createBtn = document.getElementById('createBtn');
const createSpinner = document.getElementById('createSpinner');

// Fast DevOps Actions
const seedDataBtn = document.getElementById('seedDataBtn');
const clearAllBtn = document.getElementById('clearAllBtn');
const exportCsvBtn = document.getElementById('exportCsvBtn');

// Items Table & Filters
const getItemsBtn = document.getElementById('getItemsBtn');
const getSpinner = document.getElementById('getSpinner');
const searchInput = document.getElementById('searchInput');
const clearSearchBtn = document.getElementById('clearSearchBtn');
const filterCategory = document.getElementById('filterCategory');
const filterStatus = document.getElementById('filterStatus');
const itemsTable = document.getElementById('itemsTable');
const itemsTableBody = document.getElementById('itemsTableBody');
const emptyPlaceholder = document.getElementById('emptyPlaceholder');

// Edit Modal
const editModal = document.getElementById('editModal');
const editItemForm = document.getElementById('editItemForm');
const editItemId = document.getElementById('editItemId');
const editItemName = document.getElementById('editItemName');
const editItemCategory = document.getElementById('editItemCategory');
const editItemStatus = document.getElementById('editItemStatus');
const editItemDescription = document.getElementById('editItemDescription');
const closeModalBtn = document.getElementById('closeModalBtn');
const cancelModalBtn = document.getElementById('cancelModalBtn');
const editSpinner = document.getElementById('editSpinner');

// Theme & Toast
const themeToggleBtn = document.getElementById('themeToggleBtn');
const themeIcon = document.getElementById('themeIcon');
const toastContainer = document.getElementById('toastContainer');

// ============================================================================
// 1. Toast Notification System
// ============================================================================
function showToast(type, message) {
  const toast = document.createElement('div');
  toast.className = `toast ${type}`;

  const iconText = type === 'success' ? '✓' : (type === 'error' ? '⚠' : 'ℹ');
  toast.innerHTML = `
    <span class="toast-icon">${iconText}</span>
    <span class="toast-msg">${escapeHtml(message)}</span>
  `;

  toastContainer.appendChild(toast);

  // Auto remove after 4.5 seconds
  setTimeout(() => {
    toast.style.opacity = '0';
    toast.style.transform = 'translateY(15px)';
    toast.style.transition = 'all 0.25s ease';
    setTimeout(() => toast.remove(), 250);
  }, 4500);
}

// ============================================================================
// 2. Dark / Light Theme Toggle
// ============================================================================
function initTheme() {
  const savedTheme = localStorage.getItem('cloudops-theme') || 
    (window.matchMedia && window.matchMedia('(prefers-color-scheme: dark)').matches ? 'dark' : 'light');

  setTheme(savedTheme);

  themeToggleBtn.addEventListener('click', () => {
    const current = document.documentElement.getAttribute('data-theme') || 'light';
    const next = current === 'dark' ? 'light' : 'dark';
    setTheme(next);
  });
}

function setTheme(theme) {
  document.documentElement.setAttribute('data-theme', theme);
  localStorage.setItem('cloudops-theme', theme);
  themeIcon.textContent = theme === 'dark' ? '☀️' : '🌙';
}

// ============================================================================
// 3. System Telemetry & Azure SQL Diagnostics
// ============================================================================
async function fetchTelemetry() {
  try {
    const res = await fetch(`${API_BASE}/api/system-info`);
    if (!res.ok) throw new Error(`HTTP ${res.status}`);
    const data = await res.json();

    // Machine Name / Hostname (Crucial for VM demo!)
    hostMachineName.textContent = data.machineName || 'Unknown';
    telemetryOs.textContent = (data.os || 'Linux/Windows').split(' ')[0];
    telemetryMemory.textContent = `${data.memoryUsageMb} MB`;
    kpiUptime.textContent = data.uptime ? data.uptime.split(' ').slice(0, 2).join(' ') : '--';
    kpiDbLatency.textContent = `${data.dbLatencyMs} ms`;

    // Database Status
    dbProviderName.textContent = data.dbProvider || 'Database';
    dbStatusDetails.textContent = data.dbMessage || 'OK';

    if (data.dbConnected) {
      dbBadge.className = 'badge badge-success';
      dbBadge.textContent = data.dbConfigured ? 'Azure SQL Connected' : 'In-Memory Ready';
      dbPulse.className = 'pulse-dot online';
    } else {
      dbBadge.className = 'badge badge-danger';
      dbBadge.textContent = 'Database Offline';
      dbPulse.className = 'pulse-dot offline';
    }
  } catch (err) {
    console.error('Telemetry fetch failed:', err);
    dbBadge.className = 'badge badge-danger';
    dbBadge.textContent = 'API Offline';
    dbStatusDetails.textContent = 'Backend server unreachable.';
    dbPulse.className = 'pulse-dot offline';
    hostMachineName.textContent = 'Offline';
  }
}

// ============================================================================
// 4. Fetch & Render Items
// ============================================================================
async function fetchItems() {
  getItemsBtn.disabled = true;
  getSpinner.classList.remove('hidden');

  try {
    const query = new URLSearchParams();
    const q = searchInput.value.trim();
    const cat = filterCategory.value;
    const stat = filterStatus.value;

    if (q) query.append('q', q);
    if (cat && cat !== 'All') query.append('category', cat);
    if (stat && stat !== 'All') query.append('status', stat);

    const url = `${API_BASE}/api/items${query.toString() ? '?' + query.toString() : ''}`;
    const res = await fetch(url);

    if (!res.ok) {
      throw new Error(`Failed to fetch items (${res.status})`);
    }

    currentItems = await res.json();
    renderItems(currentItems);
    updateKpis(currentItems);
  } catch (err) {
    console.error('Fetch items error:', err);
    showToast('error', `Error loading items: ${err.message}`);
  } finally {
    getItemsBtn.disabled = false;
    getSpinner.classList.add('hidden');
  }
}

function updateKpis(items) {
  kpiTotalItems.textContent = items.length;
  const activeCount = items.filter(i => (i.status || '').toLowerCase() === 'active').length;
  kpiActiveItems.textContent = activeCount;
}

function renderItems(items) {
  itemsTableBody.innerHTML = '';

  if (!items || items.length === 0) {
    itemsTable.classList.add('hidden');
    emptyPlaceholder.classList.remove('hidden');
    return;
  }

  emptyPlaceholder.classList.add('hidden');
  itemsTable.classList.remove('hidden');

  items.forEach(item => {
    const tr = document.createElement('tr');
    const category = item.category || 'General';
    const status = item.status || 'Active';

    tr.innerHTML = `
      <td><span class="item-id-pill">#${item.id}</span></td>
      <td>
        <div class="res-title-cell">
          <span class="res-name">${escapeHtml(item.name)}</span>
          ${item.description ? `<span class="res-desc">${escapeHtml(item.description)}</span>` : ''}
        </div>
      </td>
      <td>
        <span class="category-badge category-${category}">${category}</span>
      </td>
      <td>
        <span class="status-pill status-${status}">
          <span class="status-dot"></span>
          ${status}
        </span>
      </td>
      <td>
        <span class="res-desc" style="white-space: nowrap;">${formatDate(item.createdAt)}</span>
      </td>
      <td>
        <div class="table-actions">
          <button class="btn-icon-action" title="Edit resource" onclick="openEditModal(${item.id})">
            ✏️
          </button>
          <button class="btn-icon-action delete" title="Delete resource" onclick="deleteItem(${item.id}, '${escapeHtml(item.name)}')">
            🗑️
          </button>
        </div>
      </td>
    `;
    itemsTableBody.appendChild(tr);
  });
}

// ============================================================================
// 5. Create Item Action
// ============================================================================
async function handleCreateItem(e) {
  e.preventDefault();

  const name = itemNameInput.value.trim();
  const category = itemCategoryInput.value;
  const status = itemStatusInput.value;
  const description = itemDescInput.value.trim();

  if (!name) {
    showToast('error', 'Resource Name is required.');
    itemNameInput.focus();
    return;
  }

  createBtn.disabled = true;
  createSpinner.classList.remove('hidden');

  try {
    const res = await fetch(`${API_BASE}/api/items`, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ name, category, status, description })
    });

    if (!res.ok) {
      const err = await res.json().catch(() => ({}));
      throw new Error(err.error || `Failed with status ${res.status}`);
    }

    const created = await res.json();
    showToast('success', `Created resource "${created.name}" (#${created.id})`);

    // Reset inputs
    itemNameInput.value = '';
    itemDescInput.value = '';

    await fetchItems();
    await fetchTelemetry();
  } catch (err) {
    console.error('Create error:', err);
    showToast('error', `Failed to create: ${err.message}`);
  } finally {
    createBtn.disabled = false;
    createSpinner.classList.add('hidden');
  }
}

// ============================================================================
// 6. Edit Item Modal Actions
// ============================================================================
window.openEditModal = function(id) {
  const item = currentItems.find(i => i.id === id);
  if (!item) return;

  editItemId.value = item.id;
  editItemName.value = item.name;
  editItemCategory.value = item.category || 'General';
  editItemStatus.value = item.status || 'Active';
  editItemDescription.value = item.description || '';

  editModal.classList.remove('hidden');
  editItemName.focus();
};

function closeEditModal() {
  editModal.classList.add('hidden');
}

async function handleSaveEdit(e) {
  e.preventDefault();

  const id = editItemId.value;
  const name = editItemName.value.trim();
  const category = editItemCategory.value;
  const status = editItemStatus.value;
  const description = editItemDescription.value.trim();

  if (!name) {
    showToast('error', 'Name cannot be blank.');
    return;
  }

  editSpinner.classList.remove('hidden');

  try {
    const res = await fetch(`${API_BASE}/api/items/${id}`, {
      method: 'PUT',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ name, category, status, description })
    });

    if (!res.ok) {
      throw new Error(`Failed to update (${res.status})`);
    }

    showToast('success', `Resource #${id} updated successfully!`);
    closeEditModal();
    await fetchItems();
  } catch (err) {
    showToast('error', `Update error: ${err.message}`);
  } finally {
    editSpinner.classList.add('hidden');
  }
}

// ============================================================================
// 7. Delete Item Action
// ============================================================================
window.deleteItem = async function(id, name) {
  if (!confirm(`Are you sure you want to delete resource #${id} ("${name}")?`)) {
    return;
  }

  try {
    const res = await fetch(`${API_BASE}/api/items/${id}`, {
      method: 'DELETE'
    });

    if (!res.ok) throw new Error(`Status ${res.status}`);

    showToast('success', `Deleted resource #${id}`);
    await fetchItems();
    await fetchTelemetry();
  } catch (err) {
    showToast('error', `Failed to delete item: ${err.message}`);
  }
};

// ============================================================================
// 8. DevOps Fast Actions (Seed, Clear All, Export CSV)
// ============================================================================
async function handleSeedData() {
  seedDataBtn.disabled = true;
  try {
    const res = await fetch(`${API_BASE}/api/items/seed`, { method: 'POST' });
    if (!res.ok) throw new Error(`HTTP ${res.status}`);
    const data = await res.json();
    showToast('success', data.message || 'Sample cloud resources added!');
    await fetchItems();
    await fetchTelemetry();
  } catch (err) {
    showToast('error', `Seed failed: ${err.message}`);
  } finally {
    seedDataBtn.disabled = false;
  }
}

async function handleClearAll() {
  if (!confirm('Warning: This will delete ALL resources from the database. Proceed?')) {
    return;
  }

  clearAllBtn.disabled = true;
  try {
    const res = await fetch(`${API_BASE}/api/items/all`, { method: 'DELETE' });
    if (!res.ok) throw new Error(`HTTP ${res.status}`);
    showToast('info', 'All items deleted from database.');
    await fetchItems();
    await fetchTelemetry();
  } catch (err) {
    showToast('error', `Clear all failed: ${err.message}`);
  } finally {
    clearAllBtn.disabled = false;
  }
}

function handleExportCsv() {
  if (!currentItems || currentItems.length === 0) {
    showToast('info', 'No items available to export.');
    return;
  }

  const headers = ['ID', 'Name', 'Category', 'Status', 'Description', 'CreatedAtUtc'];
  const rows = currentItems.map(i => [
    i.id,
    `"${(i.name || '').replace(/"/g, '""')}"`,
    `"${(i.category || '').replace(/"/g, '""')}"`,
    `"${(i.status || '').replace(/"/g, '""')}"`,
    `"${(i.description || '').replace(/"/g, '""')}"`,
    `"${i.createdAt || ''}"`
  ]);

  const csvContent = 'data:text/csv;charset=utf-8,' + [headers.join(','), ...rows.map(e => e.join(','))].join('\n');
  const encodedUri = encodeURI(csvContent);
  const link = document.createElement('a');
  link.setAttribute('href', encodedUri);
  link.setAttribute('download', `cloudops_resources_${new Date().toISOString().slice(0,10)}.csv`);
  document.body.appendChild(link);
  link.click();
  link.remove();
  showToast('success', `Exported ${currentItems.length} resources to CSV.`);
}

// ============================================================================
// 9. Utilities & Helpers
// ============================================================================
function escapeHtml(str) {
  if (!str) return '';
  return String(str)
    .replace(/&/g, '&amp;')
    .replace(/</g, '&lt;')
    .replace(/>/g, '&gt;')
    .replace(/"/g, '&quot;')
    .replace(/'/g, '&#039;');
}

function formatDate(dateStr) {
  if (!dateStr) return '—';
  try {
    const d = new Date(dateStr);
    return d.toLocaleDateString() + ' ' + d.toLocaleTimeString([], { hour: '2-digit', minute: '2-digit' });
  } catch (_) {
    return dateStr;
  }
}

// ============================================================================
// 10. Event Listeners Initialization
// ============================================================================
document.addEventListener('DOMContentLoaded', () => {
  initTheme();

  // Create Form
  createItemForm.addEventListener('submit', handleCreateItem);

  // Edit Modal
  editItemForm.addEventListener('submit', handleSaveEdit);
  closeModalBtn.addEventListener('click', closeEditModal);
  cancelModalBtn.addEventListener('click', closeEditModal);
  editModal.addEventListener('click', (e) => {
    if (e.target === editModal) closeEditModal();
  });

  // Buttons
  getItemsBtn.addEventListener('click', fetchItems);
  refreshTelemetryBtn.addEventListener('click', fetchTelemetry);
  seedDataBtn.addEventListener('click', handleSeedData);
  clearAllBtn.addEventListener('click', handleClearAll);
  exportCsvBtn.addEventListener('click', handleExportCsv);

  // Search & Filter
  let debounceTimer;
  searchInput.addEventListener('input', () => {
    clearSearchBtn.classList.toggle('hidden', !searchInput.value);
    clearTimeout(debounceTimer);
    debounceTimer = setTimeout(fetchItems, 250);
  });

  clearSearchBtn.addEventListener('click', () => {
    searchInput.value = '';
    clearSearchBtn.classList.add('hidden');
    fetchItems();
  });

  filterCategory.addEventListener('change', fetchItems);
  filterStatus.addEventListener('change', fetchItems);

  // Initial Load
  fetchTelemetry();
  fetchItems();

  // Auto-refresh telemetry every 30 seconds
  setInterval(fetchTelemetry, 30000);
});
