<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="com.bankapp.model.Account, java.util.List, java.text.NumberFormat, java.util.Locale" %>
<%
    if (session.getAttribute("customerId") == null) {
        response.sendRedirect(request.getContextPath() + "/customer/login"); return;
    }
    String customerName  = (String) session.getAttribute("customerName");
    String customerEmail = (String) session.getAttribute("customerEmail");
    @SuppressWarnings("unchecked")
    List<Account> myAccounts = (List<Account>) request.getAttribute("myAccounts");
    NumberFormat fmt = NumberFormat.getCurrencyInstance(new Locale("en","IN"));
    String preSelectedAccountId = request.getParameter("fromAccountId");
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Transfer Money — BankApp</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css?v=2">
    <style>
        /* ── Transfer hero ─────────────────────────────────── */
        .transfer-hero {
            display: flex; align-items: center; gap: 14px;
            background: linear-gradient(135deg, rgba(99,102,241,.15), rgba(16,185,129,.08));
            border: 1px solid rgba(99,102,241,.25);
            border-radius: var(--radius-lg); padding: 20px 24px; margin-bottom: 28px;
        }
        .transfer-hero-icon { font-size: 40px; line-height: 1; }
        .transfer-hero h2 { font-size: 20px; font-weight: 800; color: var(--text-primary); margin: 0 0 4px; }
        .transfer-hero p  { font-size: 13px; color: var(--text-muted); margin: 0; }

        /* ── Flow row ──────────────────────────────────────── */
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
        .flow-box .fb-value { font-size: 14px; font-weight: 700; color: var(--text-primary); margin-top: 4px; word-break: break-all; }
        .flow-arrow { font-size: 22px; color: var(--accent-blue); flex-shrink: 0; }

        /* ── Balance chip ──────────────────────────────────── */
        .bal-chip {
            display: inline-flex; align-items: center; gap: 6px;
            background: rgba(16,185,129,.10); border: 1px solid rgba(16,185,129,.25);
            border-radius: 100px; padding: 4px 12px; font-size: 12px; font-weight: 700;
            color: #10b981; margin-top: 6px;
        }

        /* ── Security note ─────────────────────────────────── */
        .security-note {
            display: flex; align-items: center; gap: 10px;
            background: rgba(245,158,11,.08); border: 1px solid rgba(245,158,11,.25);
            border-radius: var(--radius-md); padding: 12px 16px; margin-bottom: 20px;
            font-size: 12.5px; color: #f59e0b; font-weight: 500;
        }
        .security-note .sn-icon { font-size: 18px; }

        /* ── Pay mode pills ────────────────────────────────── */
        .pay-modes { display: grid; grid-template-columns: repeat(4, 1fr); gap: 10px; }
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

        /* ── Password wrapper ──────────────────────────────── */
        .pwd-wrapper { position: relative; }
        .pwd-wrapper .form-control { padding-right: 44px; }
        .pwd-toggle {
            position: absolute; right: 12px; top: 50%; transform: translateY(-50%);
            background: none; border: none; cursor: pointer; font-size: 16px;
            color: var(--text-muted); padding: 0;
        }

        /* ── No accounts empty state ───────────────────────── */
        .no-account-tip {
            display: flex; flex-direction: column; align-items: center; gap: 12px;
            padding: 40px 20px; text-align: center;
        }
        .no-account-tip .na-icon { font-size: 52px; }
        .no-account-tip p { color: var(--text-muted); font-size: 14px; }
    </style>
</head>
<body>

<div class="app-layout">
    <aside class="sidebar">
        <div class="sidebar-brand">
            <div class="brand-icon">🏦</div>
            <div class="brand-text"><h2>BankApp</h2><span>Customer Portal</span></div>
        </div>
        <nav class="sidebar-nav">
            <div class="nav-label">My Account</div>
            <a href="${pageContext.request.contextPath}/customer/dashboard" class="nav-item">
                <span class="nav-icon">🏠</span><span>My Applications</span>
            </a>
            <a href="${pageContext.request.contextPath}/customer/apply" class="nav-item">
                <span class="nav-icon">📋</span><span>Apply for Account</span>
            </a>
            <a href="${pageContext.request.contextPath}/customer/transfer" class="nav-item active">
                <span class="nav-icon">🔁</span><span>Transfer Money</span>
            </a>
        </nav>
        <div class="sidebar-footer">
            <div class="user-card">
                <div class="user-avatar"><%= customerName.substring(0,1).toUpperCase() %></div>
                <div class="user-info">
                    <div class="user-name"><%= customerName %></div>
                    <div class="user-role">Customer</div>
                </div>
                <a href="${pageContext.request.contextPath}/customer/logout" class="logout-btn" title="Logout">⬅</a>
            </div>
        </div>
    </aside>

    <div class="main-content">
        <header class="topbar">
            <div class="topbar-title">
                <h1>Transfer Money</h1>
                <p>Send funds to any bank account securely</p>
            </div>
            <div class="topbar-spacer"></div>
            <a href="${pageContext.request.contextPath}/customer/dashboard" class="btn btn-ghost btn-sm">← Dashboard</a>
        </header>

        <main class="page-content">

            <% if (request.getAttribute("errorMsg") != null) { %>
            <div class="alert alert-error">⚠️ &nbsp;<%= request.getAttribute("errorMsg") %></div>
            <% } %>
            <% if ("success".equals(request.getParameter("msg"))) { %>
            <div class="alert alert-success">✅ &nbsp;Transfer successful! The amount has been debited and the beneficiary has been notified.</div>
            <% } %>

            <div class="transfer-hero">
                <div class="transfer-hero-icon">🔁</div>
                <div>
                    <h2>Send Money</h2>
                    <p>Transfers are secured with your login password. Internal bank transfers are instant — external transfers are processed as outgoing debits.</p>
                </div>
            </div>

            <% if (myAccounts == null || myAccounts.isEmpty()) { %>
            <!-- No bank account linked yet -->
            <div class="card">
                <div class="card-body">
                    <div class="no-account-tip">
                        <div class="na-icon">🏦</div>
                        <p>You don't have an active bank account linked to your profile yet.</p>
                        <a href="${pageContext.request.contextPath}/customer/apply" class="btn btn-primary">
                            📋 &nbsp;Apply for an Account
                        </a>
                    </div>
                </div>
            </div>
            <% } else { %>

            <div class="card">
                <div class="card-header">
                    <span class="card-title">💳 Transfer Details</span>
                    <span style="color:var(--text-muted);font-size:12px;">Password required to confirm</span>
                </div>
                <div class="card-body">
                    <form id="customer-transfer-form" method="POST" action="${pageContext.request.contextPath}/customer/transfer">

                        <!-- Flow preview -->
                        <div class="flow-row">
                            <div class="flow-box">
                                <div class="fb-label">From (Your Account)</div>
                                <div class="fb-value" id="from-preview">Select below ↓</div>
                                <div id="from-bal" class="bal-chip" style="display:none;">💰 <span id="from-bal-val"></span></div>
                            </div>
                            <div class="flow-arrow">⟶</div>
                            <div class="flow-box">
                                <div class="fb-label">Beneficiary</div>
                                <div class="fb-value" id="to-preview">Enter details below ↓</div>
                            </div>
                        </div>

                        <!-- Source account -->
                        <div class="form-group">
                            <label class="form-label" for="fromAccountId">Your Account *</label>
                            <select id="fromAccountId" name="fromAccountId" class="form-control" required onchange="updateFromPreview(this)">
                                <option value="">— Select your account —</option>
                                <% for (Account a : myAccounts) {
                                    boolean isSel = String.valueOf(a.getId()).equals(preSelectedAccountId);
                                %>
                                <option value="<%= a.getId() %>"
                                    data-num="<%= a.getAccountNumber() %>"
                                    data-name="<%= a.getHolderName() %>"
                                    data-bal="<%= fmt.format(a.getBalance()) %>"
                                    data-balraw="<%= a.getBalance() %>"
                                    <%= isSel ? "selected" : "" %>>
                                    <%= a.getAccountNumber() %> — <%= a.getAccountType().toUpperCase() %> (<%= fmt.format(a.getBalance()) %>)
                                </option>
                                <% } %>
                            </select>
                        </div>

                        <!-- Beneficiary row -->
                        <div style="display:grid;grid-template-columns:1fr 1fr;gap:16px;">
                            <div class="form-group">
                                <label class="form-label" for="toAccountNumber">Beneficiary Account No. *</label>
                                <input id="toAccountNumber" type="text" name="toAccountNumber" class="form-control"
                                       placeholder="e.g. 100000000005" required
                                       oninput="updateToPreview()">
                            </div>
                            <div class="form-group">
                                <label class="form-label" for="ifscCode">IFSC Code *</label>
                                <input id="ifscCode" type="text" name="ifscCode" class="form-control"
                                       placeholder="e.g. AMIT0000613" required
                                       value="AMIT0000613"
                                       style="text-transform:uppercase;"
                                       oninput="this.value = this.value.toUpperCase(); updateToPreview();">
                                <div style="font-size:11px;color:var(--text-muted);margin-top:4px;">
                                    🏦 Default: Amith Cooperative Bank — change if sending to another bank
                                </div>
                            </div>
                        </div>

                        <div class="form-group">
                            <label class="form-label" for="beneficiaryName">Beneficiary Full Name *</label>
                            <input id="beneficiaryName" type="text" name="beneficiaryName" class="form-control"
                                   placeholder="Full legal name as on account"
                                   required oninput="updateToPreview()">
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

                        <!-- Security confirmation -->
                        <div class="security-note">
                            <span class="sn-icon">🔐</span>
                            <span>Enter your login password to authorise this transfer. This is an additional security check.</span>
                        </div>

                        <div class="form-group">
                            <label class="form-label" for="loginPassword">Your Login Password *</label>
                            <div class="pwd-wrapper">
                                <input id="loginPassword" type="password" name="loginPassword" class="form-control"
                                       placeholder="Enter your BankApp login password" required autocomplete="current-password">
                                <button type="button" class="pwd-toggle" onclick="togglePwd('loginPassword', this)">👁️</button>
                            </div>
                        </div>

                        <div class="form-actions">
                            <button id="cust-transfer-btn" type="submit" class="btn btn-primary">
                                🔁 &nbsp;Send Money
                            </button>
                            <a href="${pageContext.request.contextPath}/customer/dashboard" class="btn btn-ghost">Cancel</a>
                        </div>
                    </form>
                </div>
            </div>
            <% } %>

        </main>
    </div>
</div>

<%@ include file="/WEB-INF/includes/footer.jspf" %>
<div id="toast-container" class="toast-container"></div>
<script src="${pageContext.request.contextPath}/js/app.js"></script>
<script>
function updateFromPreview(sel) {
    const opt = sel.options[sel.selectedIndex];
    const el  = document.getElementById('from-preview');
    const balEl = document.getElementById('from-bal');
    const balValEl = document.getElementById('from-bal-val');
    if (opt.value) {
        el.textContent = opt.dataset.num + ' / ' + opt.dataset.name;
        balEl.style.display = 'inline-flex';
        balValEl.textContent = opt.dataset.bal;
    } else {
        el.textContent = 'Select below ↓';
        balEl.style.display = 'none';
    }
}

function updateToPreview() {
    const acc  = document.getElementById('toAccountNumber').value;
    const name = document.getElementById('beneficiaryName').value;
    const el   = document.getElementById('to-preview');
    if (acc || name) {
        el.textContent = (name || '—') + (acc ? ' · ' + acc : '');
    } else {
        el.textContent = 'Enter details below ↓';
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

// Auto-init from-preview if an account is pre-selected
(function() {
    const sel = document.getElementById('fromAccountId');
    if (sel && sel.value) updateFromPreview(sel);
})();

// Client-side balance guard
document.getElementById('customer-transfer-form') &&
document.getElementById('customer-transfer-form').addEventListener('submit', function(e) {
    const sel = document.getElementById('fromAccountId');
    if (!sel || !sel.value) return;
    const opt = sel.options[sel.selectedIndex];
    const bal = parseFloat(opt.dataset.balraw) || 0;
    const amt = parseFloat(document.getElementById('transfer-amount').value) || 0;
    if (amt > bal) {
        e.preventDefault();
        showToast('Insufficient balance! Available: ' + opt.dataset.bal, 'error');
    }
});
</script>
</body>
</html>
