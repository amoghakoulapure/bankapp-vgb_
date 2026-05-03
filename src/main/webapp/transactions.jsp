<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="com.bankapp.model.Account, com.bankapp.model.Transaction, java.util.List, java.text.NumberFormat, java.util.Locale" %>
<%
    if (session.getAttribute("loggedIn") == null) {
        response.sendRedirect(request.getContextPath() + "/login"); return;
    }
    String username = (String) session.getAttribute("username");
    Account account = (Account) request.getAttribute("account");
    @SuppressWarnings("unchecked")
    List<Transaction> transactions = (List<Transaction>) request.getAttribute("transactions");
    NumberFormat fmt = NumberFormat.getCurrencyInstance(new Locale("en","IN"));
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Transactions — Amith Cooperative Bank</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css?v=2">
    <style>
        /* ── Payment Mode Pills ─────────────────────────── */
        .pay-modes {
            display: grid;
            grid-template-columns: repeat(4, 1fr);
            gap: 10px;
            margin-bottom: 6px;
        }
        @media(max-width:640px){ .pay-modes { grid-template-columns: repeat(2,1fr); } }
        .pay-mode-card {
            border: 2px solid var(--border);
            border-radius: var(--radius-md);
            padding: 12px 8px;
            text-align: center;
            cursor: pointer;
            transition: var(--transition);
            background: var(--bg-card);
        }
        .pay-mode-card:hover { border-color: var(--accent-blue); background: rgba(99,102,241,.06); }
        .pay-mode-card input[type="radio"] { display: none; }
        .pay-mode-card.selected {
            border-color: var(--accent-blue);
            background: rgba(99,102,241,.12);
            box-shadow: 0 0 0 1px var(--accent-blue);
        }
        .pay-mode-card .pm-icon { font-size: 22px; margin-bottom: 4px; }
        .pay-mode-card .pm-name { font-size: 11px; font-weight: 600; color: var(--text-secondary); letter-spacing:.3px; }
        .pay-mode-card.selected .pm-name { color: var(--accent-blue); }

        /* ── Txn type toggle ────────────────────────────── */
        .txn-toggle { display:flex; gap:10px; margin-bottom:18px; }
        .txn-btn {
            flex:1; padding:11px; border-radius:var(--radius-md);
            border:2px solid var(--border); background:var(--bg-card);
            color:var(--text-muted); font-weight:600; font-size:13px;
            cursor:pointer; transition:var(--transition); text-align:center;
        }
        .txn-btn:hover { border-color:var(--border-accent); color:var(--text-primary); }
        .txn-btn.credit.active { border-color:#10b981; background:rgba(16,185,129,.12); color:#10b981; }
        .txn-btn.debit.active  { border-color:#f43f5e; background:rgba(244,63,94,.12); color:#f43f5e; }

        /* ── Payment mode badge in table ────────────────── */
        .pm-badge {
            display:inline-flex; align-items:center; gap:4px;
            padding:2px 8px; border-radius:100px; font-size:10px; font-weight:600;
            background:rgba(99,102,241,.1); color:var(--accent-blue); letter-spacing:.3px;
        }
        .ref-num { font-size:10px; color:var(--text-muted); letter-spacing:.5px; margin-top:2px; font-family:monospace; }

        /* ── Account info bar ───────────────────────────── */
        .acc-info-bar {
            display:flex; gap:16px; flex-wrap:wrap;
            background:rgba(99,102,241,.07); border:1px solid rgba(99,102,241,.2);
            border-radius:var(--radius-md); padding:16px 20px; margin-bottom:24px;
        }
        .acc-info-item { display:flex; flex-direction:column; gap:2px; }
        .acc-info-label { font-size:10px; color:var(--text-muted); text-transform:uppercase; letter-spacing:.5px; }
        .acc-info-value { font-size:15px; font-weight:700; color:var(--text-primary); }
        .acc-info-value.balance { color:#10b981; }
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
            <a href="${pageContext.request.contextPath}/transactions" class="nav-item active"><span class="nav-icon">💸</span><span>Transactions</span></a>
            <a href="${pageContext.request.contextPath}/transfer" class="nav-item"><span class="nav-icon">🔁</span><span>Fund Transfer</span></a>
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
                <h1>Transactions</h1>
                <p><% if (account != null) { %>Account: <%= account.getAccountNumber() %><% } else { %>Select an account below<% } %></p>
            </div>
            <div class="topbar-spacer"></div>
            <a href="${pageContext.request.contextPath}/accounts" class="btn btn-ghost btn-sm">← Accounts</a>
        </header>

        <main class="page-content">

            <% if (request.getAttribute("errorMsg") != null) { %>
            <div class="alert alert-error">⚠️ &nbsp;<%= request.getAttribute("errorMsg") %></div>
            <% } %>
            <% if ("success".equals(request.getParameter("msg"))) { %>
            <div class="alert alert-success">✅ &nbsp;Transaction recorded successfully!</div>
            <% } %>

            <% if (account != null) { %>

            <!-- Account info bar -->
            <div class="acc-info-bar">
                <div class="acc-info-item">
                    <span class="acc-info-label">Account Number</span>
                    <span class="acc-info-value"><%= account.getAccountNumber() %></span>
                </div>
                <div class="acc-info-item">
                    <span class="acc-info-label">Holder</span>
                    <span class="acc-info-value"><%= account.getHolderName() %></span>
                </div>
                <div class="acc-info-item">
                    <span class="acc-info-label">Type</span>
                    <span class="acc-info-value"><%= account.getAccountType().toUpperCase() %></span>
                </div>
                <div class="acc-info-item">
                    <span class="acc-info-label">Current Balance</span>
                    <span class="acc-info-value balance"><%= fmt.format(account.getBalance()) %></span>
                </div>
            </div>

            <!-- ══ New Transaction Form ══════════════════════════════════ -->
            <div class="card" style="margin-bottom:24px;">
                <div class="card-header">
                    <span class="card-title">➕ New Transaction</span>
                    <% if (account != null) { %>
                    <a href="${pageContext.request.contextPath}/transfer?accountId=<%= account.getId() %>"
                       class="btn btn-ghost btn-sm" style="font-size:12px;">
                        🔁 &nbsp;Fund Transfer
                    </a>
                    <% } %>
                </div>
                <div class="card-body">

                    <form id="txn-form" method="POST" action="${pageContext.request.contextPath}/transactions">
                        <input type="hidden" name="accountId" value="<%= account.getId() %>">
                        <input type="hidden" id="txnTypeInput" name="txnType" value="credit">

                        <!-- Type toggle -->
                        <div class="txn-toggle">
                            <div class="txn-btn credit active" id="btn-credit"
                                 onclick="setTxnType('credit')">
                                💚 &nbsp;Credit (Deposit / Receive)
                            </div>
                            <div class="txn-btn debit" id="btn-debit"
                                 onclick="setTxnType('debit')">
                                🔴 &nbsp;Debit (Withdraw / Pay)
                            </div>
                        </div>

                        <!-- Payment mode -->
                        <div class="form-group">
                            <label class="form-label">Payment Mode *</label>
                            <div class="pay-modes" id="pay-modes-grid">
                                <label class="pay-mode-card selected" onclick="selectMode(this,'upi')">
                                    <input type="radio" name="paymentMode" value="upi" checked>
                                    <div class="pm-icon">📲</div>
                                    <div class="pm-name">UPI</div>
                                </label>
                                <label class="pay-mode-card" onclick="selectMode(this,'neft')">
                                    <input type="radio" name="paymentMode" value="neft">
                                    <div class="pm-icon">🏛️</div>
                                    <div class="pm-name">NEFT</div>
                                </label>
                                <label class="pay-mode-card" onclick="selectMode(this,'rtgs')">
                                    <input type="radio" name="paymentMode" value="rtgs">
                                    <div class="pm-icon">⚡</div>
                                    <div class="pm-name">RTGS</div>
                                </label>
                                <label class="pay-mode-card" onclick="selectMode(this,'imps')">
                                    <input type="radio" name="paymentMode" value="imps">
                                    <div class="pm-icon">🚀</div>
                                    <div class="pm-name">IMPS</div>
                                </label>
                                <label class="pay-mode-card" onclick="selectMode(this,'card')">
                                    <input type="radio" name="paymentMode" value="card">
                                    <div class="pm-icon">💳</div>
                                    <div class="pm-name">Card</div>
                                </label>
                                <label class="pay-mode-card" onclick="selectMode(this,'digital_transfer')">
                                    <input type="radio" name="paymentMode" value="digital_transfer">
                                    <div class="pm-icon">🌐</div>
                                    <div class="pm-name">Digital Transfer</div>
                                </label>
                                <label class="pay-mode-card" onclick="selectMode(this,'cash')">
                                    <input type="radio" name="paymentMode" value="cash">
                                    <div class="pm-icon">💵</div>
                                    <div class="pm-name">Cash</div>
                                </label>
                                <label class="pay-mode-card" onclick="selectMode(this,'cheque')">
                                    <input type="radio" name="paymentMode" value="cheque">
                                    <div class="pm-icon">📄</div>
                                    <div class="pm-name">Cheque</div>
                                </label>
                            </div>
                        </div>

                        <!-- Amount -->
                        <div class="form-group">
                            <label class="form-label" for="txn-amount">Amount (₹) *</label>
                            <input id="txn-amount" type="number" name="amount" class="form-control"
                                   placeholder="0.00" min="1" step="0.01" required
                                   style="font-size:20px;font-weight:700;letter-spacing:.5px;">
                        </div>

                        <!-- Description -->
                        <div class="form-group">
                            <label class="form-label" for="txn-desc">Description / Remark</label>
                            <input id="txn-desc" type="text" name="description" class="form-control"
                                   placeholder="e.g. Salary, Rent payment, UPI to Ravi...">
                        </div>

                        <div class="form-actions">
                            <button id="txn-submit-btn" type="submit" class="btn btn-primary">
                                💸 &nbsp;Submit Transaction
                            </button>
                            <a href="${pageContext.request.contextPath}/accounts" class="btn btn-ghost">Cancel</a>
                        </div>
                    </form>
                </div>
            </div>

            <!-- ══ Transaction History ═══════════════════════════════════ -->
            <div class="card">
                <div class="card-header">
                    <span class="card-title">📋 Transaction History</span>
                    <span style="color:var(--text-muted);font-size:12px;">
                        <%= transactions != null ? transactions.size() : 0 %> transaction(s)
                    </span>
                </div>
                <div class="card-body">
                    <% if (transactions == null || transactions.isEmpty()) { %>
                    <div class="empty-state">
                        <div class="empty-icon">💸</div>
                        <p>No transactions yet for this account.</p>
                    </div>
                    <% } else { %>
                    <div class="table-wrap">
                        <table>
                            <thead>
                                <tr>
                                    <th>Date</th>
                                    <th>Type</th>
                                    <th>Mode</th>
                                    <th>Amount</th>
                                    <th>Description</th>
                                    <th>Reference</th>
                                </tr>
                            </thead>
                            <tbody>
                            <% for (Transaction t : transactions) {
                               String modeIcon = modeIcon(t.getPaymentMode());
                               String modeLabel = modeLabel(t.getPaymentMode());
                            %>
                                <tr>
                                    <td style="font-size:12px;color:var(--text-muted);white-space:nowrap;">
                                        <%= t.getCreatedAt() != null
                                            ? new java.text.SimpleDateFormat("dd MMM yy, HH:mm").format(t.getCreatedAt()) : "—" %>
                                    </td>
                                    <td>
                                        <span class="badge badge-<%= t.getTxnType() %>">
                                            <%= "credit".equals(t.getTxnType()) ? "▲ CREDIT" : "▼ DEBIT" %>
                                        </span>
                                    </td>
                                    <td>
                                        <span class="pm-badge"><%= modeIcon %> &nbsp;<%= modeLabel %></span>
                                    </td>
                                    <td style="font-weight:700; color:<%= "credit".equals(t.getTxnType()) ? "#10b981" : "#f43f5e" %>; white-space:nowrap;">
                                        <%= "credit".equals(t.getTxnType()) ? "+" : "−" %>
                                        <%= fmt.format(t.getAmount()) %>
                                    </td>
                                    <td style="color:var(--text-secondary);font-size:13px;">
                                        <%= t.getDescription() != null ? t.getDescription() : "—" %>
                                    </td>
                                    <td>
                                        <div class="ref-num">
                                            <%= t.getReferenceNumber() != null ? t.getReferenceNumber() : "—" %>
                                        </div>
                                    </td>
                                </tr>
                            <% } %>
                            </tbody>
                        </table>
                    </div>
                    <% } %>
                </div>
            </div>

            <% } else { %>
            <!-- No account selected -->
            <div class="card">
                <div class="card-body">
                    <div class="empty-state">
                        <div class="empty-icon">👤</div>
                        <p>Select an account from <a href="${pageContext.request.contextPath}/accounts"
                           style="color:var(--accent-blue);">Accounts</a> to manage transactions.</p>
                    </div>
                </div>
            </div>
            <% } %>

        </main>
    </div>
</div>

<%!
    private String modeIcon(String mode) {
        if (mode == null) return "💵";
        switch (mode) {
            case "upi":              return "📲";
            case "neft":             return "🏛️";
            case "rtgs":             return "⚡";
            case "imps":             return "🚀";
            case "card":             return "💳";
            case "digital_transfer": return "🌐";
            case "cheque":           return "📄";
            default:                 return "💵";
        }
    }
    private String modeLabel(String mode) {
        if (mode == null) return "CASH";
        switch (mode) {
            case "upi":              return "UPI";
            case "neft":             return "NEFT";
            case "rtgs":             return "RTGS";
            case "imps":             return "IMPS";
            case "card":             return "CARD";
            case "digital_transfer": return "DIGITAL";
            case "cheque":           return "CHEQUE";
            default:                 return mode.toUpperCase();
        }
    }
%>

<%@ include file="/WEB-INF/includes/footer.jspf" %>
<div id="toast-container" class="toast-container"></div>
<script src="${pageContext.request.contextPath}/js/app.js"></script>
<script>
function setTxnType(type) {
    document.getElementById('txnTypeInput').value = type;
    document.getElementById('btn-credit').className = 'txn-btn credit' + (type==='credit'?' active':'');
    document.getElementById('btn-debit').className  = 'txn-btn debit'  + (type==='debit' ?' active':'');
}

function selectMode(card, mode) {
    document.querySelectorAll('.pay-mode-card').forEach(c => c.classList.remove('selected'));
    card.classList.add('selected');
    card.querySelector('input[type="radio"]').checked = true;
}

// Minimum balance warning for debit
document.getElementById('txn-form') && document.getElementById('txn-form').addEventListener('submit', function(e) {
    const type = document.getElementById('txnTypeInput').value;
    const amt  = parseFloat(document.getElementById('txn-amount').value) || 0;
    <% if (account != null) { %>
    const bal  = <%= account.getBalance() %>;
    if (type === 'debit' && amt > bal) {
        e.preventDefault();
        showToast('Insufficient balance! Available: ₹' + bal.toLocaleString('en-IN'), 'error');
    }
    <% } %>
});
</script>
</body>
</html>
