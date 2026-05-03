<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="com.bankapp.model.Account, java.util.List" %>
<%
    if (session.getAttribute("loggedIn") == null) {
        response.sendRedirect(request.getContextPath() + "/login"); return;
    }
    String username = (String) session.getAttribute("username");
    @SuppressWarnings("unchecked")
    List<Account> accounts = (List<Account>) request.getAttribute("accounts");
    String searchQuery = (String) request.getAttribute("searchQuery");
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Accounts — Amith Cooperative Bank</title>
    <meta name="description" content="View and manage all bank accounts.">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css?v=2">
</head>
<body>

<div class="app-layout">

    <%-- ── Sidebar ──────────────────────────────────────────── --%>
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
                    <a href="${pageContext.request.contextPath}/contact" class="nav-item">
                <span class="nav-icon">&#128222;</span><span>Contact &amp; Branch</span>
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

        <!-- Top Bar -->
        <header class="topbar">
            <div class="topbar-title">
                <h1>Accounts</h1>
                <p>Manage all bank accounts</p>
            </div>
            <div class="topbar-spacer"></div>

            <!-- Server-side search -->
            <form method="GET" action="${pageContext.request.contextPath}/accounts" class="topbar-actions">
                <div class="search-container">
                    <span class="search-icon">🔍</span>
                    <input
                        id="q"
                        type="text"
                        name="q"
                        class="search-input"
                        placeholder="Search accounts…"
                        value="<%= searchQuery != null ? searchQuery : "" %>"
                    >
                </div>
                <button type="submit" class="btn btn-ghost btn-sm">Search</button>
            </form>

            <a href="${pageContext.request.contextPath}/accounts?action=new" class="btn btn-primary btn-sm">
                ➕ &nbsp;New Account
            </a>
        </header>

        <main class="page-content">

            <% if (request.getAttribute("errorMsg") != null) { %>
            <div class="alert alert-error"><%= request.getAttribute("errorMsg") %></div>
            <% } %>

            <% if (searchQuery != null && !searchQuery.trim().isEmpty()) { %>
            <div class="alert alert-info">
                🔍 &nbsp;Search results for "<strong><%= searchQuery %></strong>"
                &nbsp;—&nbsp; <a href="${pageContext.request.contextPath}/accounts">Clear search</a>
            </div>
            <% } %>

            <!-- Accounts Table Card -->
            <div class="card">
                <div class="card-header">
                    <span class="card-title">
                        All Accounts
                        <% if (accounts != null) { %>
                        <span style="color:var(--text-muted);font-weight:400;font-size:13px;margin-left:8px;">
                            (<%= accounts.size() %> found)
                        </span>
                        <% } %>
                    </span>

                    <!-- Instant client-side filter -->
                    <div class="search-container" style="width:220px;">
                        <span class="search-icon">⚡</span>
                        <input id="instant-filter" type="text" class="search-input"
                               placeholder="Filter table…" style="width:100%;">
                    </div>
                </div>

                <div class="card-body" style="padding-top:16px;">
                    <% if (accounts == null || accounts.isEmpty()) { %>
                    <div class="empty-state">
                        <div class="empty-icon">🏦</div>
                        <p>No accounts found. <a href="${pageContext.request.contextPath}/accounts?action=new"
                           style="color:var(--accent-blue);">Create the first one →</a></p>
                    </div>
                    <% } else { %>
                    <div class="table-wrap">
                        <table>
                            <thead>
                                <tr>
                                    <th>#</th>
                                    <th>Account No.</th>
                                    <th>Holder Name</th>
                                    <th>Email</th>
                                    <th>Phone</th>
                                    <th>Type</th>
                                    <th>Balance</th>
                                    <th>Created</th>
                                    <th>Actions</th>
                                </tr>
                            </thead>
                            <tbody>
                            <% for (Account a : accounts) { %>
                                <tr>
                                    <td style="color:var(--text-muted);"><%= a.getId() %></td>
                                    <td><code style="color:var(--accent-cyan);font-size:12px;"><%= a.getAccountNumber() %></code></td>
                                    <td><strong><%= a.getHolderName() %></strong></td>
                                    <td style="color:var(--text-muted);font-size:12.5px;"><%= a.getEmail() != null ? a.getEmail() : "—" %></td>
                                    <td style="color:var(--text-muted);font-size:12.5px;"><%= a.getPhone() != null ? a.getPhone() : "—" %></td>
                                    <td>
                                        <span class="badge badge-<%= a.getAccountType() %>">
                                            <%= a.getAccountType() != null ? a.getAccountType().toUpperCase() : "SAVINGS" %>
                                        </span>
                                    </td>
                                    <td class="amount-balance">
                                        ₹<%= String.format("%,.2f", a.getBalance()) %>
                                    </td>
                                    <td style="color:var(--text-muted);font-size:12px;">
                                        <%= a.getCreatedAt() != null
                                            ? new java.text.SimpleDateFormat("dd MMM yyyy").format(a.getCreatedAt())
                                            : "—" %>
                                    </td>
                                    <td>
                                        <div class="table-actions">
                                            <a href="${pageContext.request.contextPath}/transactions?accountId=<%= a.getId() %>"
                                               class="btn-icon view" title="Transactions">💸</a>
                                            <a href="${pageContext.request.contextPath}/accounts?action=edit&id=<%= a.getId() %>"
                                               class="btn-icon edit" title="Edit">✏️</a>
                                            <a href="${pageContext.request.contextPath}/accounts?action=delete&id=<%= a.getId() %>"
                                               class="btn-icon delete" title="Delete"
                                               onclick="return confirmDelete('<%= a.getHolderName() %>')">🗑️</a>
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

        </main>
    </div>
</div>

<%@ include file="/WEB-INF/includes/footer.jspf" %>
<div id="toast-container" class="toast-container"></div>
<script src="${pageContext.request.contextPath}/js/app.js"></script>
</body>
</html>
