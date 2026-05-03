<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="com.bankapp.model.Account" %>
<%
    if (session.getAttribute("loggedIn") == null) {
        response.sendRedirect(request.getContextPath() + "/login"); return;
    }
    String username = (String) session.getAttribute("username");
    Account account = (Account) request.getAttribute("account");
    boolean editMode = Boolean.TRUE.equals(request.getAttribute("editMode"));
    String pageTitle = editMode ? "Edit Account" : "New Account";
    String formAction = editMode
        ? request.getContextPath() + "/accounts?action=update"
        : request.getContextPath() + "/accounts";
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title><%= pageTitle %> — BankApp</title>
    <meta name="description" content="<%= pageTitle %> in the Bank Account Management System.">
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
            <a href="${pageContext.request.contextPath}/accounts" class="nav-item">
                <span class="nav-icon">👤</span><span>Accounts</span>
            </a>
            <a href="${pageContext.request.contextPath}/accounts?action=new" class="nav-item<%= !editMode ? " active" : "" %>">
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
                <h1><%= pageTitle %></h1>
                <p><%= editMode ? "Update account details below" : "Fill in the details to create a new account" %></p>
            </div>
            <div class="topbar-spacer"></div>
            <a href="${pageContext.request.contextPath}/accounts" class="btn btn-ghost btn-sm">
                ← &nbsp;Back to Accounts
            </a>
        </header>

        <main class="page-content">

            <% if (request.getAttribute("errorMsg") != null) { %>
            <div class="alert alert-error">⚠️ &nbsp;<%= request.getAttribute("errorMsg") %></div>
            <% } %>

            <div class="card" style="max-width:680px;">
                <div class="card-header">
                    <span class="card-title">
                        <%= editMode ? "✏️ Edit Account" : "➕ Create Account" %>
                    </span>
                </div>
                <div class="card-body">

                    <form method="POST" action="<%= formAction %>" id="account-form">
                        <% if (editMode && account != null) { %>
                        <input type="hidden" name="id" value="<%= account.getId() %>">
                        <% } %>

                        <div class="form-grid">

                            <!-- Account Number (locked in edit mode) -->
                            <div class="form-group">
                                <label class="form-label" for="accountNumber">Account Number *</label>
                                <input
                                    id="accountNumber"
                                    type="text"
                                    name="accountNumber"
                                    class="form-control"
                                    placeholder="e.g. ACC-001234"
                                    value="<%= account != null && account.getAccountNumber() != null ? account.getAccountNumber() : "" %>"
                                    <%= editMode ? "readonly style=\"opacity:0.5;cursor:not-allowed;\"" : "" %>
                                    required
                                >
                            </div>

                            <!-- Account Type -->
                            <div class="form-group">
                                <label class="form-label" for="accountType">Account Type *</label>
                                <select id="accountType" name="accountType" class="form-control" required>
                                    <option value="">Select type…</option>
                                    <option value="savings"  <%= account != null && "savings".equals(account.getAccountType())  ? "selected" : "" %>>Savings</option>
                                    <option value="current"  <%= account != null && "current".equals(account.getAccountType())  ? "selected" : "" %>>Current</option>
                                    <option value="fixed"    <%= account != null && "fixed".equals(account.getAccountType())    ? "selected" : "" %>>Fixed Deposit</option>
                                </select>
                            </div>

                            <!-- Holder Name -->
                            <div class="form-group full">
                                <label class="form-label" for="holderName">Account Holder Name *</label>
                                <input
                                    id="holderName"
                                    type="text"
                                    name="holderName"
                                    class="form-control"
                                    placeholder="Full legal name"
                                    value="<%= account != null && account.getHolderName() != null ? account.getHolderName() : "" %>"
                                    required
                                >
                            </div>

                            <!-- Email -->
                            <div class="form-group">
                                <label class="form-label" for="email">Email Address</label>
                                <input
                                    id="email"
                                    type="email"
                                    name="email"
                                    class="form-control"
                                    placeholder="holder@example.com"
                                    value="<%= account != null && account.getEmail() != null ? account.getEmail() : "" %>"
                                >
                            </div>

                            <!-- Phone -->
                            <div class="form-group">
                                <label class="form-label" for="phone">Phone Number</label>
                                <input
                                    id="phone"
                                    type="tel"
                                    name="phone"
                                    class="form-control"
                                    placeholder="10-digit mobile number"
                                    value="<%= account != null && account.getPhone() != null ? account.getPhone() : "" %>"
                                    oninput="numbersOnly(this)"
                                >
                            </div>

                            <!-- Balance -->
                            <div class="form-group full">
                                <label class="form-label" for="balance">
                                    <%= editMode ? "Current Balance (₹)" : "Opening Balance (₹)" %>
                                </label>
                                <input
                                    id="balance"
                                    type="number"
                                    step="0.01"
                                    min="0"
                                    name="balance"
                                    class="form-control"
                                    placeholder="0.00"
                                    value="<%= account != null && account.getBalance() != null ? account.getBalance() : "0.00" %>"
                                    <%= editMode ? "readonly style=\"opacity:0.6;cursor:not-allowed;\"" : "" %>
                                >
                                <% if (editMode) { %>
                                <small style="color:var(--text-muted);font-size:11px;">
                                    ⚠️ Balance is managed through transactions. Use the Transactions page to credit/debit.
                                </small>
                                <% } %>
                            </div>

                            <!-- Buttons -->
                            <div class="form-actions">
                                <button id="submit-btn" type="submit" class="btn btn-primary">
                                    <%= editMode ? "💾 Save Changes" : "✅ Create Account" %>
                                </button>
                                <a href="${pageContext.request.contextPath}/accounts" class="btn btn-ghost">
                                    Cancel
                                </a>
                            </div>

                        </div>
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
