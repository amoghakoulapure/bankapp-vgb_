<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="com.bankapp.model.Account" %>
<%
    if (session.getAttribute("loggedIn") == null) {
        response.sendRedirect(request.getContextPath() + "/login"); return;
    }
    String username = (String) session.getAttribute("username");
    Account account = (Account) request.getAttribute("account");
    if (account == null) {
        response.sendRedirect(request.getContextPath() + "/accounts"); return;
    }
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Delete Account — BankApp</title>
    <meta name="description" content="Confirm deletion of bank account.">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css?v=2">
</head>
<body>

<div class="app-layout">

    <!-- Sidebar -->
    <aside class="sidebar">
        <div class="sidebar-brand">
            <div class="brand-icon">🏦</div>
            <div class="brand-text"><h2>BankApp</h2><span>Admin Portal</span></div>
        </div>
        <nav class="sidebar-nav">
            <div class="nav-label">Main</div>
            <a href="${pageContext.request.contextPath}/dashboard" class="nav-item">
                <span class="nav-icon">📊</span><span>Dashboard</span>
            </a>
            <a href="${pageContext.request.contextPath}/accounts" class="nav-item active">
                <span class="nav-icon">👤</span><span>Accounts</span>
            </a>
            <a href="${pageContext.request.contextPath}/accounts?action=new" class="nav-item">
                <span class="nav-icon">➕</span><span>New Account</span>
            </a>
            <a href="${pageContext.request.contextPath}/transactions" class="nav-item">
                <span class="nav-icon">💸</span><span>Transactions</span>
            </a>
        </nav>
        <div class="sidebar-footer">
            <div class="user-card">
                <div class="user-avatar"><%= username.substring(0,1).toUpperCase() %></div>
                <div class="user-info">
                    <div class="user-name"><%= username %></div>
                    <div class="user-role">Administrator</div>
                </div>
                <a href="${pageContext.request.contextPath}/logout" class="logout-btn" title="Logout">⬅</a>
            </div>
        </div>
    </aside>

    <div class="main-content">
        <header class="topbar">
            <div class="topbar-title">
                <h1>Delete Account</h1>
                <p>This action is permanent and cannot be undone</p>
            </div>
            <div class="topbar-spacer"></div>
            <a href="${pageContext.request.contextPath}/accounts" class="btn btn-ghost btn-sm">← Back</a>
        </header>

        <main class="page-content">
            <div class="card confirm-card">
                <div class="card-body" style="text-align:center;">

                    <!-- Warning icon -->
                    <div class="confirm-icon">🗑️</div>
                    <div class="confirm-title">Delete Account?</div>
                    <div class="confirm-subtitle">
                        You are about to permanently delete the following account.<br>
                        All associated transactions will also be deleted.
                    </div>

                    <!-- Account Preview -->
                    <div class="account-preview">
                        <div class="preview-row">
                            <span class="key">Account Number</span>
                            <span class="val"><code style="color:var(--accent-cyan);"><%= account.getAccountNumber() %></code></span>
                        </div>
                        <div class="preview-row">
                            <span class="key">Holder Name</span>
                            <span class="val"><%= account.getHolderName() %></span>
                        </div>
                        <div class="preview-row">
                            <span class="key">Account Type</span>
                            <span class="val"><span class="badge badge-<%= account.getAccountType() %>"><%= account.getAccountType().toUpperCase() %></span></span>
                        </div>
                        <div class="preview-row">
                            <span class="key">Balance</span>
                            <span class="val amount-balance">₹<%= String.format("%,.2f", account.getBalance()) %></span>
                        </div>
                    </div>

                    <!-- Actions -->
                    <form method="POST" action="${pageContext.request.contextPath}/accounts?action=delete"
                          style="display:flex;gap:12px;justify-content:center;">
                        <input type="hidden" name="id" value="<%= account.getId() %>">
                        <button id="confirm-delete-btn" type="submit" class="btn btn-danger">
                            🗑️ &nbsp;Yes, Delete Permanently
                        </button>
                        <a href="${pageContext.request.contextPath}/accounts" class="btn btn-ghost">
                            Cancel
                        </a>
                    </form>

                </div>
            </div>
        </main>
    </div>
</div>

<div id="toast-container" class="toast-container"></div>
<script src="${pageContext.request.contextPath}/js/app.js"></script>
</body>
</html>
