<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="com.bankapp.model.AccountApplication, java.util.List" %>
<%
    if (session.getAttribute("loggedIn") == null) {
        response.sendRedirect(request.getContextPath() + "/login"); return;
    }
    String username = (String) session.getAttribute("username");
    @SuppressWarnings("unchecked")
    List<AccountApplication> apps = (List<AccountApplication>) request.getAttribute("applications");
    String activeFilter = (String)  request.getAttribute("activeFilter");
    Integer pendingCount = (Integer) request.getAttribute("pendingCount");
    if (pendingCount == null) pendingCount = 0;
    String approvedAcc = request.getParameter("acc");
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Account Applications — BankApp Admin</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css?v=2">
    <style>
        .filter-tabs { display:flex; gap:8px; margin-bottom:20px; flex-wrap:wrap; }
        .filter-tab {
            padding:7px 16px; border-radius:100px; font-size:12px; font-weight:600;
            border:1px solid var(--border); background:var(--bg-card); color:var(--text-muted);
            cursor:pointer; transition:var(--transition); text-decoration:none;
        }
        .filter-tab:hover { border-color:var(--border-accent); color:var(--text-primary); }
        .filter-tab.active { background:var(--gradient-primary); color:white; border-color:transparent; }

        .status-pill {
            display:inline-flex; align-items:center; gap:5px;
            padding:3px 10px; border-radius:100px; font-size:11px; font-weight:600;
        }
        .status-pending  { background:rgba(245,158,11,0.15);  color:#f59e0b; }
        .status-approved { background:rgba(16,185,129,0.15);  color:#10b981; }
        .status-rejected { background:rgba(244,63,94,0.15);   color:#f43f5e; }

        /* Approve/Reject inline forms */
        .action-panel {
            display:none; margin-top:12px; padding:14px;
            background:rgba(255,255,255,0.03);
            border:1px solid var(--border); border-radius:var(--radius-md);
        }
        .action-panel.show { display:block; }
        .action-panel textarea {
            width:100%; padding:9px 12px; border-radius:var(--radius-sm);
            background:rgba(255,255,255,0.05); border:1px solid var(--border);
            color:var(--text-primary); font-size:13px; resize:vertical; margin-bottom:10px;
        }
        .action-panel textarea:focus { outline:none; border-color:var(--accent-blue); }
        .action-btns { display:flex; gap:8px; }
        .pending-badge {
            display:inline-flex; align-items:center; justify-content:center;
            background:var(--accent-red); color:white;
            font-size:10px; font-weight:700; border-radius:100px;
            min-width:18px; height:18px; padding:0 5px;
        }
    </style>
</head>
<body>

<div class="app-layout">

    <!-- Admin Sidebar (same as other admin pages) -->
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
            <a href="${pageContext.request.contextPath}/accounts" class="nav-item">
                <span class="nav-icon">👤</span><span>Accounts</span>
            </a>
            <a href="${pageContext.request.contextPath}/accounts?action=new" class="nav-item">
                <span class="nav-icon">➕</span><span>New Account</span>
            </a>
            <a href="${pageContext.request.contextPath}/transactions" class="nav-item">
                <span class="nav-icon">💸</span><span>Transactions</span>
            </a>
            <div class="nav-label" style="margin-top:8px;">Customer Portal</div>
            <a href="${pageContext.request.contextPath}/admin/applications" class="nav-item active">
                <span class="nav-icon">📋</span>
                <span>Applications
                    <% if (pendingCount > 0) { %>
                    <span class="pending-badge"><%= pendingCount %></span>
                    <% } %>
                </span>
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
        <header class="topbar">
            <div class="topbar-title">
                <h1>Account Applications</h1>
                <p>Review and approve or reject customer requests</p>
            </div>
            <div class="topbar-spacer"></div>
            <% if (pendingCount > 0) { %>
            <span class="badge badge-debit" style="font-size:13px;padding:6px 14px;">
                ⏳ <%= pendingCount %> Pending
            </span>
            <% } %>
        </header>

        <main class="page-content">

            <% if (request.getAttribute("errorMsg") != null) { %>
            <div class="alert alert-error">⚠️ &nbsp;<%= request.getAttribute("errorMsg") %></div>
            <% } %>
            <% if ("approved".equals(request.getParameter("msg")) && approvedAcc != null) { %>
            <div class="alert alert-success">
                ✅ &nbsp;Application approved! Account number assigned: <strong><%= approvedAcc %></strong>
            </div>
            <% } %>
            <% if ("rejected".equals(request.getParameter("msg"))) { %>
            <div class="alert alert-error">❌ &nbsp;Application rejected.</div>
            <% } %>

            <!-- Filter Tabs -->
            <div class="filter-tabs">
                <a href="${pageContext.request.contextPath}/admin/applications"
                   class="filter-tab <%= "all".equals(activeFilter) ? "active" : "" %>">All</a>
                <a href="${pageContext.request.contextPath}/admin/applications?filter=pending"
                   class="filter-tab <%= "pending".equals(activeFilter) ? "active" : "" %>">⏳ Pending</a>
                <a href="${pageContext.request.contextPath}/admin/applications?filter=approved"
                   class="filter-tab <%= "approved".equals(activeFilter) ? "active" : "" %>">✅ Approved</a>
                <a href="${pageContext.request.contextPath}/admin/applications?filter=rejected"
                   class="filter-tab <%= "rejected".equals(activeFilter) ? "active" : "" %>">❌ Rejected</a>
            </div>

            <div class="card">
                <div class="card-header">
                    <span class="card-title">
                        Applications
                        <% if (apps != null) { %>
                        <span style="color:var(--text-muted);font-weight:400;font-size:13px;margin-left:8px;">
                            (<%= apps.size() %> found)
                        </span>
                        <% } %>
                    </span>
                </div>
                <div class="card-body" style="padding-top:12px;">

                    <% if (apps == null || apps.isEmpty()) { %>
                    <div class="empty-state">
                        <div class="empty-icon">📋</div>
                        <p>No applications found for this filter.</p>
                    </div>
                    <% } else { %>

                    <div class="table-wrap">
                        <table>
                            <thead>
                                <tr>
                                    <th>#</th>
                                    <th>Name</th>
                                    <th>Email</th>
                                    <th>Phone</th>
                                    <th>PAN</th>
                                    <th>Type</th>
                                    <th>Applied</th>
                                    <th>Status</th>
                                    <th>Acc. No.</th>
                                    <th>Action</th>
                                </tr>
                            </thead>
                            <tbody>
                            <% for (AccountApplication a : apps) { %>
                                <tr>
                                    <td style="color:var(--text-muted);"><%= a.getId() %></td>
                                    <td><strong><%= a.getFullName() %></strong></td>
                                    <td style="font-size:12.5px;color:var(--text-muted);"><%= a.getEmail() %></td>
                                    <td style="font-size:12.5px;color:var(--text-muted);"><%= a.getPhone() %></td>
                                    <td><code style="font-size:11px;color:var(--accent-cyan);"><%= a.getPan() %></code></td>
                                    <td>
                                        <span class="badge badge-<%= a.getAccountType() %>">
                                            <%= a.getAccountType().toUpperCase() %>
                                        </span>
                                    </td>
                                    <td style="font-size:12px;color:var(--text-muted);">
                                        <%= a.getCreatedAt() != null
                                            ? new java.text.SimpleDateFormat("dd MMM yy").format(a.getCreatedAt()) : "—" %>
                                    </td>
                                    <td>
                                        <span class="status-pill status-<%= a.getStatus() %>">
                                            <%= "pending".equals(a.getStatus())  ? "⏳" :
                                                "approved".equals(a.getStatus()) ? "✅" : "❌" %>
                                            &nbsp;<%= a.getStatus().toUpperCase() %>
                                        </span>
                                    </td>
                                    <td>
                                        <% if (a.getAssignedAccountNumber() != null) { %>
                                        <code style="color:var(--accent-blue);font-size:12px;letter-spacing:1px;">
                                            <%= a.getAssignedAccountNumber() %>
                                        </code>
                                        <% } else { %>
                                        <span style="color:var(--text-muted);">—</span>
                                        <% } %>
                                    </td>
                                    <td>
                                        <% if ("pending".equals(a.getStatus())) { %>
                                        <div style="display:flex;flex-direction:column;gap:4px;">
                                            <!-- Address tooltip -->
                                            <small style="color:var(--text-muted);font-size:10px;max-width:140px;display:block;">
                                                📍 <%= a.getAddress().length() > 30
                                                    ? a.getAddress().substring(0,30) + "…"
                                                    : a.getAddress() %>
                                            </small>
                                            <div style="display:flex;gap:6px;">
                                                <button class="btn btn-success btn-sm"
                                                        onclick="togglePanel(<%= a.getId() %>,'approve')">
                                                    ✅ Approve
                                                </button>
                                                <button class="btn btn-danger btn-sm"
                                                        onclick="togglePanel(<%= a.getId() %>,'reject')">
                                                    ❌ Reject
                                                </button>
                                            </div>
                                            <!-- Approve panel -->
                                            <div id="panel-<%= a.getId() %>-approve" class="action-panel">
                                                <form method="POST"
                                                      action="${pageContext.request.contextPath}/admin/applications?action=approve&id=<%= a.getId() %>">
                                                    <input type="hidden" name="id"     value="<%= a.getId() %>">
                                                    <input type="hidden" name="action" value="approve">
                                                    <textarea name="adminNote" rows="2"
                                                              placeholder="Optional note for the customer..."></textarea>
                                                    <div class="action-btns">
                                                        <button type="submit" class="btn btn-success btn-sm">
                                                            ✅ Confirm Approve
                                                        </button>
                                                        <button type="button" class="btn btn-ghost btn-sm"
                                                                onclick="hidePanel(<%= a.getId() %>)">Cancel</button>
                                                    </div>
                                                </form>
                                            </div>
                                            <!-- Reject panel -->
                                            <div id="panel-<%= a.getId() %>-reject" class="action-panel">
                                                <form method="POST"
                                                      action="${pageContext.request.contextPath}/admin/applications?action=reject&id=<%= a.getId() %>">
                                                    <input type="hidden" name="id"     value="<%= a.getId() %>">
                                                    <input type="hidden" name="action" value="reject">
                                                    <textarea name="adminNote" rows="2"
                                                              placeholder="Reason for rejection..." required></textarea>
                                                    <div class="action-btns">
                                                        <button type="submit" class="btn btn-danger btn-sm">
                                                            ❌ Confirm Reject
                                                        </button>
                                                        <button type="button" class="btn btn-ghost btn-sm"
                                                                onclick="hidePanel(<%= a.getId() %>)">Cancel</button>
                                                    </div>
                                                </form>
                                            </div>
                                        </div>
                                        <% } else { %>
                                        <span style="color:var(--text-muted);font-size:12px;">
                                            <%= a.getAdminNote() != null ? a.getAdminNote() : "—" %>
                                        </span>
                                        <% } %>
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
<script>
function togglePanel(id, type) {
    ['approve','reject'].forEach(t => {
        const el = document.getElementById('panel-' + id + '-' + t);
        if (el) el.classList.toggle('show', t === type && !el.classList.contains('show'));
    });
}
function hidePanel(id) {
    ['approve','reject'].forEach(t => {
        const el = document.getElementById('panel-' + id + '-' + t);
        if (el) el.classList.remove('show');
    });
}
</script>
</body>
</html>
