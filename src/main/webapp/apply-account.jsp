<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%
    if (session.getAttribute("customerId") == null) {
        response.sendRedirect(request.getContextPath() + "/customer/login"); return;
    }
    String customerName  = (String) session.getAttribute("customerName");
    String customerEmail = (String) session.getAttribute("customerEmail");
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Apply for Account — BankApp</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css?v=2">
    <style>
        .acc-type-grid {
            display: grid;
            grid-template-columns: repeat(2, 1fr);
            gap: 12px;
            margin-bottom: 4px;
        }
        .acc-type-card {
            border: 2px solid var(--border);
            border-radius: var(--radius-md);
            padding: 16px;
            cursor: pointer;
            transition: var(--transition);
            text-align: center;
        }
        .acc-type-card:hover { border-color: var(--accent-blue); background: rgba(99,102,241,0.06); }
        .acc-type-card input[type="radio"] { display: none; }
        .acc-type-card.selected {
            border-color: var(--accent-blue);
            background: rgba(99,102,241,0.1);
        }
        .acc-type-card .type-icon { font-size: 28px; margin-bottom: 6px; }
        .acc-type-card .type-name { font-size: 14px; font-weight: 600; color: var(--text-primary); }
        .acc-type-card .type-desc { font-size: 11px; color: var(--text-muted); margin-top: 3px; }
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
            <a href="${pageContext.request.contextPath}/customer/apply" class="nav-item active">
                <span class="nav-icon">📋</span><span>Apply for Account</span>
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
                <h1>Apply for New Account</h1>
                <p>Fill in your details — admin will review within 1–2 working days</p>
            </div>
            <div class="topbar-spacer"></div>
            <a href="${pageContext.request.contextPath}/customer/dashboard" class="btn btn-ghost btn-sm">← Back</a>
        </header>

        <main class="page-content">

            <% if (request.getAttribute("errorMsg") != null) { %>
            <div class="alert alert-error">⚠️ &nbsp;<%= request.getAttribute("errorMsg") %></div>
            <% } %>

            <div class="card" style="max-width:680px;">
                <div class="card-header"><span class="card-title">📋 Account Application Form</span></div>
                <div class="card-body">

                    <form id="apply-form" method="POST" action="${pageContext.request.contextPath}/customer/apply">

                        <div class="form-grid">

                            <!-- Full Name -->
                            <div class="form-group full">
                                <label class="form-label" for="fullName">Full Name * <small style="color:var(--text-muted);text-transform:none;">(as on PAN card)</small></label>
                                <input id="fullName" type="text" name="fullName" class="form-control"
                                       placeholder="Your legal full name" required
                                       value="<%= customerName != null ? customerName : "" %>">
                            </div>

                            <!-- Email -->
                            <div class="form-group">
                                <label class="form-label" for="app-email">Email Address *</label>
                                <input id="app-email" type="email" name="email" class="form-control"
                                       placeholder="your@email.com" required
                                       value="<%= customerEmail != null ? customerEmail : "" %>">
                            </div>

                            <!-- Phone -->
                            <div class="form-group">
                                <label class="form-label" for="app-phone">Phone Number *</label>
                                <input id="app-phone" type="tel" name="phone" class="form-control"
                                       placeholder="10-digit mobile" required oninput="numbersOnly(this)">
                            </div>

                            <!-- PAN -->
                            <div class="form-group">
                                <label class="form-label" for="app-pan">PAN Number *</label>
                                <input id="app-pan" type="text" name="pan" class="form-control"
                                       placeholder="e.g. ABCDE1234F" required maxlength="10"
                                       style="text-transform:uppercase;">
                            </div>

                            <!-- Address -->
                            <div class="form-group full">
                                <label class="form-label" for="app-address">Residential Address *</label>
                                <textarea id="app-address" name="address" class="form-control"
                                          rows="3" placeholder="Door no., Street, City, State, PIN" required
                                          style="resize:vertical;"></textarea>
                            </div>

                            <!-- Account Type Cards -->
                            <div class="form-group full">
                                <label class="form-label">Account Type *</label>
                                <div class="acc-type-grid" id="acc-type-grid">
                                    <label class="acc-type-card" onclick="selectType(this,'savings')">
                                        <input type="radio" name="accountType" value="savings">
                                        <div class="type-icon">💰</div>
                                        <div class="type-name">Savings Account</div>
                                        <div class="type-desc">Earn interest, daily transactions</div>
                                    </label>
                                    <label class="acc-type-card" onclick="selectType(this,'current')">
                                        <input type="radio" name="accountType" value="current">
                                        <div class="type-icon">💳</div>
                                        <div class="type-name">Current Account</div>
                                        <div class="type-desc">For businesses, unlimited txns</div>
                                    </label>
                                    <label class="acc-type-card" onclick="selectType(this,'student')">
                                        <input type="radio" name="accountType" value="student">
                                        <div class="type-icon">🎓</div>
                                        <div class="type-name">Student Account</div>
                                        <div class="type-desc">Zero balance, student benefits</div>
                                    </label>
                                    <label class="acc-type-card" onclick="selectType(this,'fixed')">
                                        <input type="radio" name="accountType" value="fixed">
                                        <div class="type-icon">📈</div>
                                        <div class="type-name">Fixed Deposit</div>
                                        <div class="type-desc">Higher interest, fixed tenure</div>
                                    </label>
                                </div>
                            </div>

                            <!-- Submit -->
                            <div class="form-actions">
                                <button id="apply-submit-btn" type="submit" class="btn btn-primary">
                                    📤 &nbsp;Submit Application
                                </button>
                                <a href="${pageContext.request.contextPath}/customer/dashboard" class="btn btn-ghost">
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

<%@ include file="/WEB-INF/includes/footer.jspf" %>
<div id="toast-container" class="toast-container"></div>
<script src="${pageContext.request.contextPath}/js/app.js"></script>
<script>
function selectType(card, type) {
    document.querySelectorAll('.acc-type-card').forEach(c => c.classList.remove('selected'));
    card.classList.add('selected');
    card.querySelector('input[type="radio"]').checked = true;
}

// Require account type selection before submit
document.getElementById('apply-form').addEventListener('submit', function(e) {
    const selected = document.querySelector('input[name="accountType"]:checked');
    if (!selected) {
        e.preventDefault();
        showToast('Please select an account type.', 'error');
    }
});
</script>
</body>
</html>
