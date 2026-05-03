<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="com.bankapp.model.Account, com.bankapp.model.AccountApplication, com.bankapp.model.Transaction" %>
<%@ page import="java.util.List, java.text.NumberFormat, java.util.Locale, java.math.BigDecimal" %>
<%
    if (session.getAttribute("customerId") == null) {
        response.sendRedirect(request.getContextPath() + "/customer/login"); return;
    }
    String customerName  = (String) session.getAttribute("customerName");
    String customerEmail = (String) session.getAttribute("customerEmail");

    @SuppressWarnings("unchecked")
    List<AccountApplication> apps = (List<AccountApplication>) request.getAttribute("applications");
    @SuppressWarnings("unchecked")
    List<Account> myAccounts = (List<Account>) request.getAttribute("myAccounts");
    @SuppressWarnings("unchecked")
    List<Transaction> transactions = (List<Transaction>) request.getAttribute("transactions");

    NumberFormat fmt = NumberFormat.getCurrencyInstance(new Locale("en","IN"));

    // Compute total balance across all accounts
    BigDecimal totalBalance = BigDecimal.ZERO;
    if (myAccounts != null) {
        for (Account a : myAccounts) {
            if (a.getBalance() != null) totalBalance = totalBalance.add(a.getBalance());
        }
    }

    boolean hasAccounts = (myAccounts != null && !myAccounts.isEmpty());
    int txnCount = (transactions != null) ? transactions.size() : 0;
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>My Dashboard — BankApp</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css?v=2">
    <style>
        /* ── Status pills ──────────────────────────────────── */
        .status-pill {
            display:inline-flex; align-items:center; gap:5px;
            padding:4px 12px; border-radius:100px; font-size:12px; font-weight:600;
        }
        .status-pending  { background:rgba(245,158,11,0.15);  color:#f59e0b; }
        .status-approved { background:rgba(16,185,129,0.15);  color:#10b981; }
        .status-rejected { background:rgba(244,63,94,0.15);   color:#f43f5e; }

        /* ── Hero balance cards ─────────────────────────────── */
        .balance-grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(220px, 1fr));
            gap: 16px;
            margin-bottom: 28px;
        }
        .balance-card {
            position: relative; overflow: hidden;
            background: var(--bg-card);
            border: 1px solid var(--border);
            border-radius: var(--radius-lg);
            padding: 22px 24px;
            transition: var(--transition);
        }
        .balance-card:hover { border-color: var(--border-accent); transform: translateY(-2px); box-shadow: 0 8px 30px rgba(0,0,0,.08); }
        .balance-card.primary {
            background: linear-gradient(135deg, rgba(99,102,241,.18) 0%, rgba(16,185,129,.10) 100%);
            border-color: rgba(99,102,241,.30);
        }
        .bc-icon { font-size: 28px; margin-bottom: 10px; }
        .bc-label { font-size: 11px; text-transform: uppercase; letter-spacing: .6px; color: var(--text-muted); margin-bottom: 6px; }
        .bc-value { font-size: 26px; font-weight: 800; color: var(--text-primary); letter-spacing: -.5px; }
        .bc-value.green { color: #10b981; }
        .bc-sub { font-size: 12px; color: var(--text-muted); margin-top: 4px; }
        .bc-glow {
            position: absolute; right: -20px; top: -20px; width: 100px; height: 100px;
            background: radial-gradient(circle, rgba(99,102,241,.15), transparent 70%);
            border-radius: 50%; pointer-events: none;
        }

        /* ── Quick action buttons ──────────────────────────── */
        .quick-actions {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(140px, 1fr));
            gap: 12px;
            margin-bottom: 28px;
        }
        .quick-btn {
            display: flex; flex-direction: column; align-items: center; gap: 8px;
            padding: 18px 12px; border-radius: var(--radius-lg);
            border: 1.5px solid var(--border); background: var(--bg-card);
            text-decoration: none; color: var(--text-primary);
            transition: var(--transition); cursor: pointer; text-align: center;
        }
        .quick-btn:hover { border-color: var(--accent-blue); background: rgba(99,102,241,.07); transform: translateY(-2px); }
        .quick-btn .qb-icon { font-size: 28px; }
        .quick-btn .qb-label { font-size: 12px; font-weight: 600; color: var(--text-secondary); }
        .quick-btn.primary-btn { border-color: rgba(99,102,241,.4); background: rgba(99,102,241,.08); }
        .quick-btn.primary-btn .qb-label { color: var(--accent-blue); }

        /* ── Account detail card (per account) ─────────────── */
        .account-detail-card {
            display: flex; align-items: center; justify-content: space-between; flex-wrap: wrap; gap: 16px;
            background: linear-gradient(135deg, rgba(99,102,241,.10), rgba(16,185,129,.06));
            border: 1px solid rgba(99,102,241,.22);
            border-radius: var(--radius-lg); padding: 20px 24px;
            margin-bottom: 16px;
        }
        .adc-left { display: flex; flex-direction: column; gap: 4px; }
        .adc-type { font-size: 10px; text-transform: uppercase; letter-spacing: .6px; color: var(--text-muted); }
        .adc-num  { font-size: 18px; font-weight: 800; color: var(--text-primary); letter-spacing: 1px; font-family: monospace; }
        .adc-holder { font-size: 13px; color: var(--text-secondary); }
        .adc-balance {
            display: flex; flex-direction: column; align-items: flex-end; gap: 4px;
        }
        .adc-bal-label { font-size: 10px; text-transform: uppercase; letter-spacing: .5px; color: var(--text-muted); }
        .adc-bal-val { font-size: 22px; font-weight: 800; color: #10b981; }
        .adc-transfer-btn {
            display: inline-flex; align-items: center; gap: 6px;
            padding: 8px 16px; border-radius: var(--radius-md);
            background: rgba(99,102,241,.12); border: 1px solid rgba(99,102,241,.3);
            color: var(--accent-blue); font-size: 12px; font-weight: 700;
            text-decoration: none; transition: var(--transition);
        }
        .adc-transfer-btn:hover { background: rgba(99,102,241,.22); }

        /* ── Transaction row ───────────────────────────────── */
        .txn-row {
            display: flex; align-items: center; gap: 14px;
            padding: 14px 0; border-bottom: 1px solid var(--border);
            transition: var(--transition);
        }
        .txn-row:last-child { border-bottom: none; }
        .txn-row:hover { background: rgba(99,102,241,.03); border-radius: var(--radius-sm); }
        .txn-icon-wrap {
            width: 40px; height: 40px; border-radius: 50%; flex-shrink: 0;
            display: flex; align-items: center; justify-content: center; font-size: 18px;
        }
        .txn-icon-wrap.credit { background: rgba(16,185,129,.12); }
        .txn-icon-wrap.debit  { background: rgba(244,63,94,.12); }
        .txn-icon-wrap.transfer-debit  { background: rgba(99,102,241,.12); }
        .txn-meta { flex: 1; min-width: 0; }
        .txn-desc { font-size: 13px; font-weight: 600; color: var(--text-primary); white-space: nowrap; overflow: hidden; text-overflow: ellipsis; }
        .txn-sub  { font-size: 11px; color: var(--text-muted); margin-top: 2px; }
        .txn-amount { font-size: 15px; font-weight: 800; flex-shrink: 0; white-space: nowrap; }
        .txn-amount.credit { color: #10b981; }
        .txn-amount.debit  { color: #f43f5e; }

        /* ── Section tab nav ───────────────────────────────── */
        .tab-nav { display: flex; gap: 4px; border-bottom: 2px solid var(--border); margin-bottom: 20px; }
        .tab-btn {
            padding: 10px 18px; font-size: 13px; font-weight: 600;
            border: none; background: none; cursor: pointer; color: var(--text-muted);
            border-bottom: 2px solid transparent; margin-bottom: -2px; transition: var(--transition);
        }
        .tab-btn.active { color: var(--accent-blue); border-bottom-color: var(--accent-blue); }
        .tab-panel { display: none; }
        .tab-panel.active { display: block; }

        /* ── Payment mode badge ────────────────────────────── */
        .pm-badge {
            display:inline-flex; align-items:center; gap:3px;
            padding:2px 7px; border-radius:100px; font-size:10px; font-weight:600;
            background:rgba(99,102,241,.1); color:var(--accent-blue); letter-spacing:.3px;
        }
        .transfer-badge {
            display:inline-flex; align-items:center; gap:3px;
            padding:2px 7px; border-radius:100px; font-size:10px; font-weight:600;
        }
        .transfer-badge.internal { background:rgba(16,185,129,.1); color:#10b981; }
        .transfer-badge.external { background:rgba(99,102,241,.1); color:var(--accent-blue); }
    </style>
</head>
<body>

<div class="app-layout">

    <!-- Sidebar -->
    <aside class="sidebar">
        <div class="sidebar-brand">
            <div class="brand-icon">🏦</div>
            <div class="brand-text"><h2>BankApp</h2><span>Customer Portal</span></div>
        </div>
        <nav class="sidebar-nav">
            <div class="nav-label">My Account</div>
            <a href="${pageContext.request.contextPath}/customer/dashboard" class="nav-item active">
                <span class="nav-icon">🏠</span><span>Dashboard</span>
            </a>
            <a href="${pageContext.request.contextPath}/customer/apply" class="nav-item">
                <span class="nav-icon">📋</span><span>Apply for Account</span>
            </a>
            <% if (hasAccounts) { %>
            <a href="${pageContext.request.contextPath}/customer/transfer" class="nav-item">
                <span class="nav-icon">🔁</span><span>Transfer Money</span>
            </a>
            <% } %>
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
                <h1>My Dashboard</h1>
                <p>Welcome back, <%= customerName %> 👋</p>
            </div>
            <div class="topbar-spacer"></div>
            <% if (hasAccounts) { %>
            <a href="${pageContext.request.contextPath}/customer/transfer" class="btn btn-primary btn-sm">
                🔁 &nbsp;Transfer Money
            </a>
            <% } else { %>
            <a href="${pageContext.request.contextPath}/customer/apply" class="btn btn-primary btn-sm">
                📋 &nbsp;Apply for Account
            </a>
            <% } %>
        </header>

        <main class="page-content">

            <% if (request.getAttribute("errorMsg") != null) { %>
            <div class="alert alert-error">⚠️ &nbsp;<%= request.getAttribute("errorMsg") %></div>
            <% } %>
            <% if ("applied".equals(request.getParameter("msg"))) { %>
            <div class="alert alert-success">✅ &nbsp;Application submitted! We'll review it shortly.</div>
            <% } %>

            <!-- ══ BALANCE OVERVIEW CARDS ════════════════════════════════ -->
            <% if (hasAccounts) { %>
            <div class="balance-grid">
                <div class="balance-card primary">
                    <div class="bc-glow"></div>
                    <div class="bc-icon">💰</div>
                    <div class="bc-label">Total Balance</div>
                    <div class="bc-value green"><%= fmt.format(totalBalance) %></div>
                    <div class="bc-sub">Across <%= myAccounts.size() %> account<%= myAccounts.size() > 1 ? "s" : "" %></div>
                </div>
                <div class="balance-card">
                    <div class="bc-glow"></div>
                    <div class="bc-icon">📊</div>
                    <div class="bc-label">Total Transactions</div>
                    <div class="bc-value"><%= txnCount %></div>
                    <div class="bc-sub">All time</div>
                </div>
                <div class="balance-card">
                    <div class="bc-glow"></div>
                    <div class="bc-icon">🔁</div>
                    <div class="bc-label">Quick Transfer</div>
                    <div class="bc-value" style="font-size:16px;margin-top:4px;">Send Money</div>
                    <div class="bc-sub" style="margin-top:8px;">
                        <a href="${pageContext.request.contextPath}/customer/transfer"
                           class="adc-transfer-btn" style="font-size:11px;padding:5px 12px;">🔁 Transfer Now</a>
                    </div>
                </div>
            </div>

            <!-- ══ ACCOUNT DETAILS ════════════════════════════════════════ -->
            <% for (Account acc : myAccounts) { %>
            <div class="account-detail-card">
                <div class="adc-left">
                    <span class="adc-type"><%= acc.getAccountType().toUpperCase() %> ACCOUNT</span>
                    <span class="adc-num"><%= acc.getAccountNumber() %></span>
                    <span class="adc-holder">👤 <%= acc.getHolderName() %></span>
                </div>
                <div class="adc-balance">
                    <span class="adc-bal-label">Available Balance</span>
                    <span class="adc-bal-val"><%= fmt.format(acc.getBalance()) %></span>
                    <a href="${pageContext.request.contextPath}/customer/transfer?fromAccountId=<%= acc.getId() %>"
                       class="adc-transfer-btn" style="margin-top:8px;">
                        🔁 Transfer
                    </a>
                </div>
            </div>
            <% } %>

            <!-- ══ TABS: TRANSACTIONS | APPLICATIONS ══════════════════════ -->
            <div class="card">
                <div class="card-body" style="padding-top:0;">
                    <div class="tab-nav">
                        <button class="tab-btn active" id="tab-txn-btn"   onclick="showTab('txn')">💸 Transactions (<%= txnCount %>)</button>
                        <button class="tab-btn"        id="tab-apps-btn"  onclick="showTab('apps')">📋 Applications (<%= apps != null ? apps.size() : 0 %>)</button>
                    </div>

                    <!-- ── TRANSACTIONS TAB ──────────────────────────────── -->
                    <div id="tab-txn" class="tab-panel active">
                        <% if (transactions == null || transactions.isEmpty()) { %>
                        <div class="empty-state">
                            <div class="empty-icon">💸</div>
                            <p>No transactions yet. Once your account has activity, it will appear here.</p>
                        </div>
                        <% } else { %>

                        <!-- Transactions list (latest 50) -->
                        <% int shown = 0;
                           for (Transaction t : transactions) {
                               if (shown >= 50) break;
                               shown++;
                               boolean isCredit   = "credit".equals(t.getTxnType());
                               boolean isTransfer = t.getBeneficiaryAccount() != null && !t.getBeneficiaryAccount().isEmpty();
                               String iconClass = isTransfer && !isCredit ? "transfer-debit" : (isCredit ? "credit" : "debit");
                               String icon      = isTransfer ? (isCredit ? "⬇️" : "🔁") : (isCredit ? "💚" : "🔴");
                               String dateStr   = t.getCreatedAt() != null
                                   ? new java.text.SimpleDateFormat("dd MMM yyyy, HH:mm").format(t.getCreatedAt()) : "—";
                        %>
                        <div class="txn-row">
                            <div class="txn-icon-wrap <%= iconClass %>"><%= icon %></div>
                            <div class="txn-meta">
                                <div class="txn-desc">
                                    <% if (isTransfer) { %>
                                        <%= isCredit ? "Received from" : "Transferred to" %>
                                        <%= t.getBeneficiaryName() != null ? t.getBeneficiaryName() : t.getBeneficiaryAccount() %>
                                    <% } else { %>
                                        <%= t.getDescription() != null ? t.getDescription() : (isCredit ? "Credit" : "Debit") %>
                                    <% } %>
                                </div>
                                <div class="txn-sub">
                                    <%= dateStr %>
                                    &nbsp;·&nbsp;
                                    <span class="pm-badge"><%= t.getPaymentMode() != null ? t.getPaymentMode().toUpperCase() : "CASH" %></span>
                                    <% if (isTransfer) { %>
                                    &nbsp;<span class="transfer-badge <%= t.getTransferType() != null ? t.getTransferType() : "" %>">
                                        <%= "internal".equals(t.getTransferType()) ? "🏦 Internal" : "🌐 External" %>
                                    </span>
                                    <% } %>
                                    <% if (t.getBeneficiaryAccount() != null && !t.getBeneficiaryAccount().isEmpty()) { %>
                                    &nbsp;· A/c: <%= t.getBeneficiaryAccount() %>
                                    <% } %>
                                </div>
                                <div style="font-size:10px;color:var(--text-muted);margin-top:2px;font-family:monospace;">
                                    Ref: <%= t.getReferenceNumber() != null ? t.getReferenceNumber() : "—" %>
                                </div>
                            </div>
                            <div class="txn-amount <%= isCredit ? "credit" : "debit" %>">
                                <%= isCredit ? "+" : "−" %><%= fmt.format(t.getAmount()) %>
                            </div>
                        </div>
                        <% } %>

                        <% if (transactions.size() > 50) { %>
                        <div style="text-align:center;padding:14px;font-size:12px;color:var(--text-muted);">
                            Showing latest 50 of <%= transactions.size() %> transactions.
                        </div>
                        <% } %>
                        <% } %>
                    </div>

                    <!-- ── APPLICATIONS TAB ──────────────────────────────── -->
                    <div id="tab-apps" class="tab-panel">
                        <% if (apps == null || apps.isEmpty()) { %>
                        <div class="empty-state">
                            <div class="empty-icon">📋</div>
                            <p>No applications yet.
                                <a href="${pageContext.request.contextPath}/customer/apply"
                                   style="color:var(--accent-blue);">Apply for an account →</a>
                            </p>
                        </div>
                        <% } else { %>
                        <div class="table-wrap">
                            <table>
                                <thead>
                                    <tr>
                                        <th>#</th>
                                        <th>Account Type</th>
                                        <th>Applied On</th>
                                        <th>Status</th>
                                        <th>Account No.</th>
                                        <th>Admin Note</th>
                                    </tr>
                                </thead>
                                <tbody>
                                <% for (AccountApplication a : apps) { %>
                                    <tr>
                                        <td style="color:var(--text-muted);"><%= a.getId() %></td>
                                        <td>
                                            <span class="badge badge-<%= a.getAccountType() %>">
                                                <%= a.getAccountType().toUpperCase() %>
                                            </span>
                                        </td>
                                        <td style="color:var(--text-muted);font-size:12px;">
                                            <%= a.getCreatedAt() != null
                                                ? new java.text.SimpleDateFormat("dd MMM yyyy").format(a.getCreatedAt()) : "—" %>
                                        </td>
                                        <td>
                                            <span class="status-pill status-<%= a.getStatus() %>">
                                                <%= "pending".equals(a.getStatus())  ? "⏳" :
                                                    "approved".equals(a.getStatus()) ? "✅" : "❌" %>
                                                &nbsp;<%= a.getStatus().toUpperCase() %>
                                            </span>
                                        </td>
                                        <td>
                                            <% if ("approved".equals(a.getStatus()) && a.getAssignedAccountNumber() != null) { %>
                                            <span style="font-family:monospace;font-weight:700;color:var(--accent-blue);">
                                                🏦 <%= a.getAssignedAccountNumber() %>
                                            </span>
                                            <% } else { %><span style="color:var(--text-muted);">—</span><% } %>
                                        </td>
                                        <td style="color:var(--text-muted);font-size:12.5px;">
                                            <%= a.getAdminNote() != null ? a.getAdminNote() : "—" %>
                                        </td>
                                    </tr>
                                <% } %>
                                </tbody>
                            </table>
                        </div>
                        <% } %>
                    </div>

                </div>
            </div>

            <% } else { %>
            <!-- ══ NO ACCOUNT YET ════════════════════════════════════════ -->
            <div class="card">
                <div class="card-body">
                    <div class="empty-state" style="padding:48px 20px;">
                        <div class="empty-icon">🏦</div>
                        <p style="font-size:15px;margin-bottom:16px;">You don't have a bank account yet.<br>
                            <span style="font-size:13px;color:var(--text-muted);">Apply below and we'll review your request shortly.</span></p>
                        <a href="${pageContext.request.contextPath}/customer/apply" class="btn btn-primary">
                            📋 &nbsp;Apply for an Account
                        </a>
                    </div>
                </div>
            </div>

            <!-- Still show applications if any -->
            <% if (apps != null && !apps.isEmpty()) { %>
            <div class="card" style="margin-top:20px;">
                <div class="card-header"><span class="card-title">📋 My Applications</span></div>
                <div class="card-body">
                    <div class="table-wrap">
                        <table>
                            <thead>
                                <tr><th>#</th><th>Type</th><th>Applied</th><th>Status</th><th>Account No.</th><th>Note</th></tr>
                            </thead>
                            <tbody>
                            <% for (AccountApplication a : apps) { %>
                                <tr>
                                    <td style="color:var(--text-muted);"><%= a.getId() %></td>
                                    <td><%= a.getAccountType().toUpperCase() %></td>
                                    <td style="font-size:12px;color:var(--text-muted);">
                                        <%= a.getCreatedAt() != null ? new java.text.SimpleDateFormat("dd MMM yyyy").format(a.getCreatedAt()) : "—" %>
                                    </td>
                                    <td>
                                        <span class="status-pill status-<%= a.getStatus() %>">
                                            <%= "pending".equals(a.getStatus()) ? "⏳" : "approved".equals(a.getStatus()) ? "✅" : "❌" %>
                                            &nbsp;<%= a.getStatus().toUpperCase() %>
                                        </span>
                                    </td>
                                    <td>
                                        <% if ("approved".equals(a.getStatus()) && a.getAssignedAccountNumber() != null) { %>
                                        <span style="font-family:monospace;font-weight:700;color:var(--accent-blue);">🏦 <%= a.getAssignedAccountNumber() %></span>
                                        <% } else { %><span style="color:var(--text-muted);">—</span><% } %>
                                    </td>
                                    <td style="font-size:12.5px;color:var(--text-muted);"><%= a.getAdminNote() != null ? a.getAdminNote() : "—" %></td>
                                </tr>
                            <% } %>
                            </tbody>
                        </table>
                    </div>
                </div>
            </div>
            <% } %>
            <% } %>

        </main>
    </div>
</div>

<%@ include file="/WEB-INF/includes/footer.jspf" %>
<div id="toast-container" class="toast-container"></div>
<script src="${pageContext.request.contextPath}/js/app.js"></script>
<script>
function showTab(name) {
    document.querySelectorAll('.tab-panel').forEach(p => p.classList.remove('active'));
    document.querySelectorAll('.tab-btn').forEach(b => b.classList.remove('active'));
    document.getElementById('tab-' + name).classList.add('active');
    document.getElementById('tab-' + name + '-btn').classList.add('active');
}
</script>
</body>
</html>
