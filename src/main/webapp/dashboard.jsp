<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="com.bankapp.model.Transaction, java.util.List" %>
<%@ taglib uri="jakarta.tags.core" prefix="c" %>
<%
    // Auth guard
    if (session.getAttribute("loggedIn") == null) {
        response.sendRedirect(request.getContextPath() + "/login");
        return;
    }
    String username = (String) session.getAttribute("username");
    Integer totalAccounts     = (Integer)    request.getAttribute("totalAccounts");
    java.math.BigDecimal totalBalance = (java.math.BigDecimal) request.getAttribute("totalBalance");
    Integer totalTransactions = (Integer)    request.getAttribute("totalTransactions");
    @SuppressWarnings("unchecked")
    List<Transaction> recentTxns = (List<Transaction>) request.getAttribute("recentTransactions");

    if (totalAccounts == null)     totalAccounts = 0;
    if (totalBalance == null)      totalBalance = java.math.BigDecimal.ZERO;
    if (totalTransactions == null) totalTransactions = 0;
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Dashboard — Amith Cooperative Bank</title>
    <meta name="description" content="Bank Account Management Dashboard — overview of all accounts and recent activity.">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css?v=2">
</head>
<body>

<div class="app-layout">

    <%-- ── Sidebar ──────────────────────────────────────────── --%>
    <aside class="sidebar">
        <div class="sidebar-brand">
            <img src="${pageContext.request.contextPath}/images/bank-logo.png"
                 alt="Amith Cooperative Bank" class="sidebar-logo-img">
            <div class="brand-text">
                <h2 class="bank-name-sf" style="font-size:12px;">AMITH COOPERATIVE</h2>
                <span>Admin Portal</span>
            </div>
        </div>

        <nav class="sidebar-nav">
            <div class="nav-label">Main</div>
            <a href="${pageContext.request.contextPath}/dashboard" class="nav-item active">
                <span class="nav-icon">📊</span>
                <span>Dashboard</span>
            </a>
            <a href="${pageContext.request.contextPath}/accounts" class="nav-item">
                <span class="nav-icon">👤</span>
                <span>Accounts</span>
            </a>
            <a href="${pageContext.request.contextPath}/accounts?action=new" class="nav-item">
                <span class="nav-icon">➕</span>
                <span>New Account</span>
            </a>
            <a href="${pageContext.request.contextPath}/transactions" class="nav-item">
                <span class="nav-icon">💸</span>
                <span>Transactions</span>
            </a>
            <%
                int pendingApps = 0;
                try {
                    pendingApps = new com.bankapp.dao.AccountApplicationDAO().countPending();
                } catch (Exception ignored) {}
            %>
            <div class="nav-label">Customer Portal</div>
            <a href="${pageContext.request.contextPath}/admin/applications" class="nav-item">
                <span class="nav-icon">📋</span>
                <span>Applications
                    <% if (pendingApps > 0) { %>
                    <span style="background:var(--accent-red);color:white;font-size:10px;font-weight:700;
                                 border-radius:100px;min-width:17px;height:17px;display:inline-flex;
                                 align-items:center;justify-content:center;padding:0 4px;margin-left:4px;">
                        <%= pendingApps %>
                    </span>
                    <% } %>
                </span>
            </a>
            <a href="${pageContext.request.contextPath}/contact" class="nav-item">
                <span class="nav-icon">📞</span><span>Contact &amp; Branch</span>
            </a>
        </nav>

        <div class="sidebar-footer">
            <div class="user-card">
                <div class="user-avatar"><%= username != null ? username.substring(0,1).toUpperCase() : "A" %></div>
                <div class="user-info">
                    <div class="user-name"><%= username %></div>
                    <div class="user-role">Administrator</div>
                </div>
                <a href="${pageContext.request.contextPath}/logout" class="logout-btn" title="Logout">⬅</a>
            </div>
        </div>
    </aside>

    <%-- ── Main Content ────────────────────────────────────── --%>
    <div class="main-content">

        <!-- Top Bar -->
        <header class="topbar">
            <div class="topbar-title">
                <h1>Dashboard</h1>
                <p>Welcome back, <%= username %> 👋</p>
            </div>
            <div class="topbar-spacer"></div>
            <div class="topbar-actions">
                <a href="${pageContext.request.contextPath}/accounts?action=new" class="btn btn-primary btn-sm">
                    ➕ &nbsp;New Account
                </a>
            </div>
        </header>

        <!-- Content -->
        <main class="page-content">

            <!-- Error Message -->
            <% if (request.getAttribute("errorMsg") != null) { %>
            <div class="alert alert-error"><%= request.getAttribute("errorMsg") %></div>
            <% } %>

            <!-- Stat Cards -->
            <div class="stat-grid">
                <div class="stat-card blue">
                    <div class="stat-icon">👥</div>
                    <div class="stat-info">
                        <div class="stat-value"><%= totalAccounts %></div>
                        <div class="stat-label">Total Accounts</div>
                    </div>
                </div>

                <div class="stat-card green">
                    <div class="stat-icon">💰</div>
                    <div class="stat-info">
                        <div class="stat-value" data-currency="<%= totalBalance %>">
                            ₹<%= String.format("%,.2f", totalBalance) %>
                        </div>
                        <div class="stat-label">Total Balance</div>
                    </div>
                </div>

                <div class="stat-card purple">
                    <div class="stat-icon">🔄</div>
                    <div class="stat-info">
                        <div class="stat-value"><%= totalTransactions %></div>
                        <div class="stat-label">Transactions</div>
                    </div>
                </div>

                <div class="stat-card cyan">
                    <div class="stat-icon">📈</div>
                    <div class="stat-info">
                        <div class="stat-value">Active</div>
                        <div class="stat-label">System Status</div>
                    </div>
                </div>
            </div>

            <!-- Recent Transactions -->
            <div class="card recent-section">
                <div class="card-header">
                    <span class="card-title">Recent Transactions</span>
                    <a href="${pageContext.request.contextPath}/accounts" class="btn btn-ghost btn-sm">
                        View Accounts →
                    </a>
                </div>
                <div class="card-body">
                    <% if (recentTxns == null || recentTxns.isEmpty()) { %>
                    <div class="empty-state">
                        <div class="empty-icon">💸</div>
                        <p>No transactions yet. Create an account and add transactions.</p>
                    </div>
                    <% } else { %>
                    <div class="table-wrap">
                        <table>
                            <thead>
                                <tr>
                                    <th>#</th>
                                    <th>Account</th>
                                    <th>Holder</th>
                                    <th>Type</th>
                                    <th>Amount</th>
                                    <th>Description</th>
                                    <th>Date</th>
                                </tr>
                            </thead>
                            <tbody>
                            <% for (Transaction t : recentTxns) { %>
                                <tr>
                                    <td><%= t.getId() %></td>
                                    <td><code><%= t.getAccountNumber() != null ? t.getAccountNumber() : "—" %></code></td>
                                    <td><%= t.getHolderName() != null ? t.getHolderName() : "—" %></td>
                                    <td>
                                        <span class="badge badge-<%= t.getTxnType() %>">
                                            <%= "credit".equals(t.getTxnType()) ? "▲" : "▼" %>
                                            &nbsp;<%= t.getTxnType().toUpperCase() %>
                                        </span>
                                    </td>
                                    <td class="<%= "credit".equals(t.getTxnType()) ? "amount-positive" : "amount-negative" %>">
                                        <%= "credit".equals(t.getTxnType()) ? "+" : "-" %>₹<%= String.format("%,.2f", t.getAmount()) %>
                                    </td>
                                    <td><%= t.getDescription() != null ? t.getDescription() : "—" %></td>
                                    <td style="color:var(--text-muted);font-size:12px;">
                                        <%= t.getCreatedAt() != null ? new java.text.SimpleDateFormat("dd MMM yyyy, HH:mm").format(t.getCreatedAt()) : "—" %>
                                    </td>
                                </tr>
                            <% } %>
                            </tbody>
                        </table>
                    </div>
                    <% } %>
                </div>
            </div>
        </main>

    </div><!-- /main-content -->

</div><!-- /app-layout -->

<%@ include file="/WEB-INF/includes/footer.jspf" %>

</div><!-- /app-layout -->

<div id="toast-container" class="toast-container"></div>
<script src="${pageContext.request.contextPath}/js/app.js"></script>
</body>
</html>
