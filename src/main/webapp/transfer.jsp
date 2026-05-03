<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="com.bankapp.model.Account, java.util.List, java.text.NumberFormat, java.util.Locale" %>
<%
    if (session.getAttribute("loggedIn") == null) {
        response.sendRedirect(request.getContextPath() + "/login"); return;
    }
    String username = (String) session.getAttribute("username");
    Account account  = (Account) request.getAttribute("account");
    @SuppressWarnings("unchecked")
    List<Account> allAccounts = (List<Account>) request.getAttribute("allAccounts");
    NumberFormat fmt = NumberFormat.getCurrencyInstance(new Locale("en","IN"));
    String preSelectedId = request.getParameter("accountId");
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Fund Transfer — Amith Cooperative Bank</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css?v=2">
    <style>
        /* ── Transfer card ───────────────────────────────── */
        .transfer-hero {
            display: flex; align-items: center; gap: 14px;
            background: linear-gradient(135deg, rgba(99,102,241,.15), rgba(16,185,129,.08));
            border: 1px solid rgba(99,102,241,.25);
            border-radius: var(--radius-lg); padding: 20px 24px; margin-bottom: 28px;
        }
        .transfer-hero-icon { font-size: 40px; line-height: 1; }
        .transfer-hero h2 { font-size: 20px; font-weight: 800; color: var(--text-primary); margin: 0 0 4px; }
        .transfer-hero p  { font-size: 13px; color: var(--text-muted); margin: 0; }

        /* ── Arrow flow indicator ─────────────────────────── */
        .flow-row {
            display: flex; align-items: center; gap: 12px;
            background: rgba(99,102,241,.06); border: 1px solid rgba(99,102,241,.15);
            border-radius: var(--radius-md); padding: 14px 18px; margin-bottom: 22px; flex-wrap: wrap;
        }
        .flow-box {
            flex: 1; min-width: 140px; background: var(--bg-card);
            border-radius: var(--radius-md); padding: 12px 16px;
            border: 1px solid var(--border);
        }
        .flow-box .fb-label { font-size: 10px; text-transform: uppercase; letter-spacing: .5px; color: var(--text-muted); }
        .flow-box .fb-value { font-size: 14px; font-weight: 700; color: var(--text-primary); margin-top: 4px; }
        .flow-arrow { font-size: 22px; color: var(--accent-blue); flex-shrink: 0; }

        /* ── Security badge ───────────────────────────────── */
        .security-note {
            display: flex; align-items: center; gap: 10px;
            background: rgba(245,158,11,.08); border: 1px solid rgba(245,158,11,.25);
            border-radius: var(--radius-md); padding: 12px 16px; margin-bottom: 20px;
            font-size: 12.5px; color: #f59e0b; font-weight: 500;
        }
        .security-note .sn-icon { font-size: 18px; }

        /* ── Pay mode pills (reuse from transactions) ───── */
        .pay-modes { display: grid; grid-template-columns: repeat(4, 1fr); gap: 10px; margin-bottom: 6px; }
        @media(max-width:640px){ .pay-modes { grid-template-columns: repeat(2,1fr); } }
        .pay-mode-card {
            border: 2px solid var(--border); border-radius: var(--radius-md);
            padding: 12px 8px; text-align: center; cursor: pointer;
            transition: var(--transition); background: var(--bg-card);
        }
        .pay-mode-card:hover { border-color: var(--accent-blue); background: rgba(99,102,241,.06); }
        .pay-mode-card input[type="radio"] { display: none; }
        .pay-mode-card.selected {
            border-color: var(--accent-blue); background: rgba(99,102,241,.12);
            box-shadow: 0 0 0 1px var(--accent-blue);
        }
        .pay-mode-card .pm-icon { font-size: 22px; margin-bottom: 4px; }
        .pay-mode-card .pm-name { font-size: 11px; font-weight: 600; color: var(--text-secondary); letter-spacing:.3px; }
        .pay-mode-card.selected .pm-name { color: var(--accent-blue); }

        /* ── Password field wrapper ───────────────────────── */
        .pwd-wrapper { position: relative; }
        .pwd-wrapper .form-control { padding-right: 44px; }
        .pwd-toggle {
            position: absolute; right: 12px; top: 50%; transform: translateY(-50%);
            background: none; border: none; cursor: pointer; font-size: 16px;
            color: var(--text-muted); padding: 0;
        }

        /* ── Transfer type badge ──────────────────────────── */
        .transfer-badge {
            display: inline-flex; align-items: center; gap: 6px;
            padding: 5px 12px; border-radius: 100px; font-size: 11px; font-weight: 700;
            letter-spacing: .4px;
        }
        .transfer-badge.internal { background: rgba(16,185,129,.12); color: #10b981; }
        .transfer-badge.external { background: rgba(99,102,241,.12); color: var(--accent-blue); }
    </style>
</head>
<body>

<div class="app-layout">
    <aside class="sidebar">
        <div class="sidebar-brand">
            <img src="${pageContext.request.contextPath}/images/bank-logo.png"
                 alt="Amith Cooperative Bank"
                 style="width:34px;height:34px;min-width:34px;border-radius:8px;object-fit:cover;flex-shrink:0;">
            <div class="brand-text">
                <h2 style="font-size:11px;background:linear-gradient(135deg,var(--accent-orange),var(--accent-grandpa));-webkit-background-clip:text;-webkit-text-fill-color:transparent;background-clip:text;font-weight:800;letter-spacing:.4px;">AMITH COOPERATIVE</h2>
                <span>Admin Portal</span>
            </div>
        </div>
        <nav class="sidebar-nav">
            <div class="nav-label">Main</div>
            <a href="${pageContext.request.contextPath}/dashboard"  class="nav-item"><span class="nav-icon">📊</span><span>Dashboard</span></a>
            <a href="${pageContext.request.contextPath}/accounts"   class="nav-item"><span class="nav-icon">👤</span><span>Accounts</span></a>
            <a href="${pageContext.request.contextPath}/accounts?action=new" class="nav-item"><span class="nav-icon">➕</span><span>New Account</span></a>
            <a href="${pageContext.request.contextPath}/transactions" class="nav-item"><span class="nav-icon">💸</span><span>Transactions</span></a>
            <a href="${pageContext.request.contextPath}/transfer"    class="nav-item active"><span class="nav-icon">🔁</span><span>Fund Transfer</span></a>
            <div class="nav-label">Customer Portal</div>
            <a href="${pageContext.request.contextPath}/admin/applications" class="nav-item"><span class="nav-icon">📋</span><span>Applications</span></a>
            <a href="${pageContext.request.contextPath}/contact" class="nav-item">
                <span class="nav-icon">&#128222;</span><span>Contact &amp; Branch</span>
            </a>
        </nav>
        <div class="sidebar-footer">
            <div class="user-card">
                <div class="user-avatar"><%= username.substring(0,1).toUpperCase() %></div>
                <div class="user-info"><div class="user-name"><%= username %></div><div class="user-role">Administrator</div></div>
                <a href="${pageContext.request.contextPath}/logout" class="logout-btn">⬅</a>
            </div>
        </div>
    </aside>

    <div class="main-content">
        <header class="topbar">
            <div class="topbar-title">
                <h1>Fund Transfer</h1>
                <p>Transfer money between accounts securely</p>
            </div>
            <div class="topbar-spacer"></div>
            <a href="${pageContext.request.contextPath}/transactions" class="btn btn-ghost btn-sm">← Transactions</a>
        </header>

        <main class="page-content">

            <% if (request.getAttribute("errorMsg") != null) { %>
            <div class="alert alert-error">⚠️ &nbsp;<%= request.getAttribute("errorMsg") %></div>
            <% } %>
            <% if ("success".equals(request.getParameter("msg"))) { %>
            <div class="alert alert-success">✅ &nbsp;Transfer completed successfully! Reference generated and balances updated.</div>
            <% } %>

            <!-- Hero banner -->
            <div class="transfer-hero">
                <div class="transfer-hero-icon">🔁</div>
                <div>
                    <h2>Initiate Fund Transfer</h2>
                    <p>All transfers are verified with admin credentials and recorded atomically. Internal transfers instantly credit the beneficiary account.</p>
                </div>
            </div>

            <div class="card">
                <div class="card-header">
                    <span class="card-title">🏦 Transfer Details</span>
                    <span style="color:var(--text-muted);font-size:12px;">Password verification required</span>
                </div>
                <div class="card-body">
                    <form id="transfer-form" method="POST" action="${pageContext.request.contextPath}/transfer">

                        <!-- ── FLOW: FROM → TO ───────────────────────────── -->
                        <div class="flow-row" id="flow-preview">
                            <div class="flow-box">
                                <div class="fb-label">From Account</div>
                                <div class="fb-value" id="from-preview">Select below ↓</div>
                            </div>
                            <div class="flow-arrow">⟶</div>
                            <div class="flow-box">
                                <div class="fb-label">Beneficiary Account</div>
                                <div class="fb-value" id="to-preview">Enter below ↓</div>
                            </div>
                        </div>

                        <!-- Source account -->
                        <div class="form-group">
                            <label class="form-label" for="fromAccountId">Source Account *</label>
                            <select id="fromAccountId" name="fromAccountId" class="form-control" required onchange="updateFromPreview(this)">
                                <option value="">— Select Account —</option>
                                <% if (allAccounts != null) { for (Account a : allAccounts) {
                                    boolean selected = (preSelectedId != null && preSelectedId.equals(String.valueOf(a.getId())));
                                %>
                                <option value="<%= a.getId() %>"
                                    data-num="<%= a.getAccountNumber() %>"
                                    data-name="<%= a.getHolderName() %>"
                                    data-bal="<%= fmt.format(a.getBalance()) %>"
                                    <%= selected ? "selected" : "" %>>
                                    <%= a.getAccountNumber() %> — <%= a.getHolderName() %> (<%= fmt.format(a.getBalance()) %>)
                                </option>
                                <% } } %>
                            </select>
                        </div>

                        <!-- Beneficiary fields in 2-col grid -->
                        <div style="display:grid;grid-template-columns:1fr 1fr;gap:16px;">
                            <div class="form-group">
                                <label class="form-label" for="toAccountNumber">Beneficiary Account No. *</label>
                                <input id="toAccountNumber" type="text" name="toAccountNumber" class="form-control"
                                       placeholder="e.g. 100000000002" required
                                       oninput="document.getElementById('to-preview').textContent = this.value || 'Enter below ↓'">
                            </div>
                            <div class="form-group">
                                <label class="form-label" for="ifscCode">IFSC Code *</label>
                                <input id="ifscCode" type="text" name="ifscCode" class="form-control"
                                       placeholder="e.g. SBIN0001234" required
                                       style="text-transform:uppercase;"
                                       oninput="this.value = this.value.toUpperCase()">
                            </div>
                        </div>

                        <div class="form-group">
                            <label class="form-label" for="beneficiaryName">Beneficiary Full Name *</label>
                            <input id="beneficiaryName" type="text" name="beneficiaryName" class="form-control"
                                   placeholder="Full legal name of the account holder" required>
                        </div>

                        <div class="form-group">
                            <label class="form-label" for="transfer-amount">Amount (₹) *</label>
                            <input id="transfer-amount" type="number" name="amount" class="form-control"
                                   placeholder="0.00" min="1" step="0.01" required
                                   style="font-size:20px;font-weight:700;letter-spacing:.5px;">
                        </div>

                        <!-- Payment Mode -->
                        <div class="form-group">
                            <label class="form-label">Payment Mode *</label>
                            <div class="pay-modes">
                                <label class="pay-mode-card" onclick="selectMode(this,'upi')">
                                    <input type="radio" name="paymentMode" value="upi">
                                    <div class="pm-icon">📲</div><div class="pm-name">UPI</div>
                                </label>
                                <label class="pay-mode-card selected" onclick="selectMode(this,'neft')">
                                    <input type="radio" name="paymentMode" value="neft" checked>
                                    <div class="pm-icon">🏛️</div><div class="pm-name">NEFT</div>
                                </label>
                                <label class="pay-mode-card" onclick="selectMode(this,'rtgs')">
                                    <input type="radio" name="paymentMode" value="rtgs">
                                    <div class="pm-icon">⚡</div><div class="pm-name">RTGS</div>
                                </label>
                                <label class="pay-mode-card" onclick="selectMode(this,'imps')">
                                    <input type="radio" name="paymentMode" value="imps">
                                    <div class="pm-icon">🚀</div><div class="pm-name">IMPS</div>
                                </label>
                            </div>
                        </div>

                        <!-- Security divider -->
                        <div class="security-note">
                            <span class="sn-icon">🔐</span>
                            <span>Enter your admin login password to authorise this transfer. This step is required for security.</span>
                        </div>

                        <div class="form-group">
                            <label class="form-label" for="adminPassword">Admin Password *</label>
                            <div class="pwd-wrapper">
                                <input id="adminPassword" type="password" name="adminPassword" class="form-control"
                                       placeholder="Enter admin password to confirm" required autocomplete="current-password">
                                <button type="button" class="pwd-toggle" onclick="togglePwd('adminPassword', this)">👁️</button>
                            </div>
                        </div>

                        <div class="form-actions">
                            <button id="transfer-submit-btn" type="submit" class="btn btn-primary">
                                🔁 &nbsp;Confirm Transfer
                            </button>
                            <a href="${pageContext.request.contextPath}/transactions" class="btn btn-ghost">Cancel</a>
                        </div>
                    </form>
                </div>
            </div>

        </main>
    </div>
</div>

<%@ include file="/WEB-INF/includes/footer.jspf" %>
<div id="toast-container" class="toast-container"></div>
<script src="${pageContext.request.contextPath}/js/app.js"></script>
<script>
// Init from-preview if pre-selected
(function() {
    const sel = document.getElementById('fromAccountId');
    if (sel && sel.value) {
        const opt = sel.options[sel.selectedIndex];
        document.getElementById('from-preview').textContent =
            opt.dataset.num + ' / ' + opt.dataset.name + ' (' + opt.dataset.bal + ')';
    }
})();

function updateFromPreview(sel) {
    const opt = sel.options[sel.selectedIndex];
    const el  = document.getElementById('from-preview');
    if (opt.value) {
        el.textContent = opt.dataset.num + ' / ' + opt.dataset.name + ' (' + opt.dataset.bal + ')';
    } else {
        el.textContent = 'Select below ↓';
    }
}

function selectMode(card, mode) {
    document.querySelectorAll('.pay-mode-card').forEach(c => c.classList.remove('selected'));
    card.classList.add('selected');
    card.querySelector('input[type="radio"]').checked = true;
}

function togglePwd(id, btn) {
    const inp = document.getElementById(id);
    if (inp.type === 'password') { inp.type = 'text'; btn.textContent = '🙈'; }
    else { inp.type = 'password'; btn.textContent = '👁️'; }
}

// Client-side balance guard
document.getElementById('transfer-form').addEventListener('submit', function(e) {
    const sel = document.getElementById('fromAccountId');
    if (!sel.value) return;
    const opt = sel.options[sel.selectedIndex];
    const balStr = opt.dataset.bal || '';
    const bal = parseFloat(balStr.replace(/[^0-9.]/g, '')) || 0;
    const amt = parseFloat(document.getElementById('transfer-amount').value) || 0;
    if (amt > bal) {
        e.preventDefault();
        showToast('Insufficient balance! Available: ' + opt.dataset.bal, 'error');
    }
});
</script>
</body>
</html>
