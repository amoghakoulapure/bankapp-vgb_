/**
 * BankApp — Client-side JS
 * Toast notifications, form enhancements, UI interactions
 */

// ── Toast System ───────────────────────────────────────────────────────────

const toastContainer = (() => {
    let el = document.getElementById('toast-container');
    if (!el) {
        el = document.createElement('div');
        el.id = 'toast-container';
        el.className = 'toast-container';
        document.body.appendChild(el);
    }
    return el;
})();

function showToast(message, type = 'info', duration = 4000) {
    const icons = { success: '✅', error: '❌', info: 'ℹ️', warning: '⚠️' };
    const toast = document.createElement('div');
    toast.className = `toast ${type}`;
    toast.innerHTML = `
        <span class="toast-icon">${icons[type] || icons.info}</span>
        <span class="toast-msg">${message}</span>
        <button class="toast-close" onclick="removeToast(this.parentElement)">✕</button>
    `;
    toastContainer.appendChild(toast);

    // Auto-remove
    setTimeout(() => removeToast(toast), duration);
}

function removeToast(toast) {
    if (!toast || toast._removing) return;
    toast._removing = true;
    toast.classList.add('hiding');
    setTimeout(() => toast.remove(), 260);
}

// ── Read URL params and show toast on page load ────────────────────────────

document.addEventListener('DOMContentLoaded', () => {
    const params = new URLSearchParams(window.location.search);
    const msg = params.get('msg');

    if (msg === 'created')  showToast('Account created successfully!', 'success');
    if (msg === 'updated')  showToast('Account updated successfully!', 'success');
    if (msg === 'deleted')  showToast('Account deleted successfully!', 'success');
    if (msg === 'success')  showToast('Transaction completed successfully!', 'success');
    if (msg === 'error')    showToast('An error occurred. Please try again.', 'error');

    // Init UI
    initPasswordToggle();
    initActiveNav();
    initTxnTabs();
    initTableSearch();
    formatCurrency();
});

// ── Password toggle ────────────────────────────────────────────────────────

function initPasswordToggle() {
    document.querySelectorAll('.input-toggle').forEach(btn => {
        btn.addEventListener('click', () => {
            const input = btn.previousElementSibling;
            if (input.type === 'password') {
                input.type = 'text';
                btn.textContent = '🙈';
            } else {
                input.type = 'password';
                btn.textContent = '👁️';
            }
        });
    });
}

// ── Highlight active nav item ──────────────────────────────────────────────

function initActiveNav() {
    const path = window.location.pathname;
    document.querySelectorAll('.nav-item[href]').forEach(item => {
        if (path.includes(item.getAttribute('href').split('?')[0])) {
            item.classList.add('active');
        }
    });
}

// ── Transaction debit/credit tabs ─────────────────────────────────────────

function initTxnTabs() {
    const tabs = document.querySelectorAll('.txn-tab');
    const hiddenInput = document.getElementById('txnTypeInput');

    tabs.forEach(tab => {
        tab.addEventListener('click', () => {
            tabs.forEach(t => t.className = 'txn-tab');
            const type = tab.dataset.type;
            tab.classList.add(type === 'credit' ? 'active-credit' : 'active-debit');
            if (hiddenInput) hiddenInput.value = type;
        });
    });

    // Default activate credit
    const creditTab = document.querySelector('.txn-tab[data-type="credit"]');
    if (creditTab) creditTab.click();
}

// ── Client-side table search (bonus, instant filter) ──────────────────────

function initTableSearch() {
    const filterInput = document.getElementById('instant-filter');
    if (!filterInput) return;

    filterInput.addEventListener('input', () => {
        const q = filterInput.value.toLowerCase();
        document.querySelectorAll('tbody tr').forEach(row => {
            const text = row.textContent.toLowerCase();
            row.style.display = text.includes(q) ? '' : 'none';
        });
    });
}

// ── Format currency cells ──────────────────────────────────────────────────

function formatCurrency() {
    document.querySelectorAll('[data-currency]').forEach(el => {
        const val = parseFloat(el.dataset.currency);
        if (!isNaN(val)) {
            el.textContent = '₹' + val.toLocaleString('en-IN', {
                minimumFractionDigits: 2,
                maximumFractionDigits: 2
            });
        }
    });
}

// ── Confirm delete (extra browser confirm) ─────────────────────────────────

function confirmDelete(accountName) {
    return confirm(`Are you sure you want to delete the account for "${accountName}"?\nThis action cannot be undone.`);
}

// ── Number only input ──────────────────────────────────────────────────────

function numbersOnly(input) {
    input.value = input.value.replace(/[^0-9.]/g, '');
}
