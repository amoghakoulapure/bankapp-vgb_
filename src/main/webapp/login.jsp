<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Admin Login — Amith Cooperative Bank</title>
    <meta name="description" content="Secure admin login for Amith Cooperative Bank Management System.">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css?v=2">
    <style>
        /* Page wrapper: flex column so footer sticks to bottom */
        .page-wrapper {
            display: flex;
            flex-direction: column;
            min-height: 100vh;
        }
        .page-center {
            flex: 1;
            display: flex;
            align-items: center;
            justify-content: center;
            padding: 48px 20px 40px;
            position: relative;
            z-index: 1;
        }
        /* Floating bank logo header strip above the card */
        .login-top-bar {
            display: flex; align-items: center; gap: 14px;
            justify-content: center;
            margin-bottom: 28px;
        }
        .login-top-bar img {
            width: 52px; height: 52px;
            border-radius: 12px; object-fit: cover;
            box-shadow: 0 4px 20px rgba(212,175,55,0.3);
        }
        .login-top-bar-text {
            display: flex; flex-direction: column; gap: 2px;
        }
        .login-bank-name {
            font-family: -apple-system, BlinkMacSystemFont, 'SF Pro Display', 'Helvetica Neue', sans-serif;
            font-size: 17px; font-weight: 800; letter-spacing: 0.5px;
            background: linear-gradient(135deg, var(--accent-orange) 0%, var(--accent-grandpa) 100%);
            -webkit-background-clip: text; -webkit-text-fill-color: transparent;
            background-clip: text; line-height: 1.2;
        }
        .login-bank-sub {
            font-size: 11px; color: var(--text-muted); letter-spacing: 0.5px;
            text-transform: uppercase;
        }

        /* Decorated login card */
        .login-card-v2 {
            width: 100%; max-width: 400px;
            background: #ffffff;
            border: 1px solid var(--border);
            border-radius: 24px;
            padding: 36px 36px 28px;
            box-shadow: var(--shadow-float);
            animation: fadeInUp 0.5s ease;
            position: relative;
            overflow: hidden;
        }
        /* Top accent line on card */
        .login-card-v2::before {
            content: '';
            position: absolute; top: 0; left: 0; right: 0; height: 3px;
            background: var(--gradient-primary);
        }

        .card-title {
            font-size: 22px; font-weight: 800; color: var(--text-primary);
            letter-spacing: -0.5px; margin-bottom: 5px;
        }
        .card-subtitle {
            font-size: 13px; color: var(--text-muted); margin-bottom: 28px;
        }

        .form-group-v2 { display: flex; flex-direction: column; gap: 6px; margin-bottom: 16px; }
        .form-label-v2 {
            font-size: 11px; font-weight: 700; letter-spacing: 1px;
            text-transform: uppercase; color: var(--text-muted);
        }
        .form-control-v2 {
            padding: 12px 14px; border-radius: 10px;
            background: #f8fafc;
            border: 1px solid var(--border);
            color: var(--text-primary); font-size: 14px;
            transition: all 0.2s; width: 100%; box-sizing: border-box;
            font-family: inherit;
        }
        .form-control-v2:focus {
            outline: none; background: #ffffff;
            border-color: var(--accent-orange);
            box-shadow: 0 0 0 3px rgba(244,58,9,0.12);
        }
        .form-control-v2::placeholder { color: var(--text-muted); }
        .pwd-wrap { position: relative; }
        .pwd-wrap .form-control-v2 { padding-right: 44px; }
        .pwd-toggle {
            position: absolute; right: 12px; top: 50%; transform: translateY(-50%);
            background: none; border: none; cursor: pointer; color: #475569;
            font-size: 16px; padding: 0; line-height: 1;
        }

        .btn-signin {
            width: 100%; padding: 13px; margin-top: 8px;
            border-radius: 10px; border: none; cursor: pointer;
            background: var(--gradient-primary);
            color: white; font-size: 15px; font-weight: 700; letter-spacing: 0.3px;
            font-family: inherit;
            box-shadow: 0 4px 15px rgba(244,58,9,0.25);
            transition: all 0.2s;
        }
        .btn-signin:hover {
            transform: translateY(-1px); box-shadow: 0 6px 20px rgba(244,58,9,0.35);
        }

        .hint-bar {
            margin-top: 18px; padding: 10px 14px; border-radius: 8px;
            background: #f8fafc; border: 1px solid var(--border);
            font-size: 11.5px; color: var(--text-muted); text-align: center;
        }
        .hint-bar span { color: var(--accent-orange); font-weight: 700; }

        .cust-link {
            text-align: center; margin-top: 14px; font-size: 12px; color: var(--text-muted);
        }
        .cust-link a {
            color: var(--accent-orange); font-weight: 700; text-decoration: none;
        }
        .cust-link a:hover { text-decoration: underline; }
    </style>
</head>
<body>

<div class="page-wrapper">

    <!-- Center section -->
    <div class="page-center">
        <div style="width:100%;max-width:400px;">

            <!-- Bank identity above card -->
            <div class="login-top-bar">
                <img src="${pageContext.request.contextPath}/images/bank-logo.png"
                     alt="Amith Cooperative Bank">
                <div class="login-top-bar-text">
                    <span class="login-bank-name">AMITH COOPERATIVE BANK</span>
                    <span class="login-bank-sub">Admin Portal &bull; Davanagere, KA</span>
                </div>
            </div>

            <!-- Card -->
            <div class="login-card-v2">
                <div class="card-title">Welcome back</div>
                <div class="card-subtitle">Sign in to your admin account</div>

                <!-- Error -->
                <% if (request.getAttribute("errorMsg") != null) { %>
                <div class="alert alert-error" style="margin-bottom:16px;">
                    &#9888;&nbsp;<%= request.getAttribute("errorMsg") %>
                </div>
                <% } %>

                <!-- Form -->
                <form method="POST" action="${pageContext.request.contextPath}/login">
                    <div class="form-group-v2">
                        <label class="form-label-v2" for="username">Username</label>
                        <input id="username" type="text" name="username"
                               class="form-control-v2"
                               placeholder="Enter your username"
                               autocomplete="username" required>
                    </div>
                    <div class="form-group-v2">
                        <label class="form-label-v2" for="password">Password</label>
                        <div class="pwd-wrap">
                            <input id="password" type="password" name="password"
                                   class="form-control-v2"
                                   placeholder="Enter your password"
                                   autocomplete="current-password" required>
                            <button type="button" class="pwd-toggle" onclick="
                                var p=document.getElementById('password');
                                p.type=p.type==='password'?'text':'password';
                                this.textContent=p.type==='password'?'\uD83D\uDC41':'\uD83D\uDC40';
                            ">&#128065;</button>
                        </div>
                    </div>

                    <button id="login-btn" type="submit" class="btn-signin">
                        Sign In &rarr;
                    </button>
                </form>

                <div class="hint-bar">
                    Demo &bull; Username: <span>admin</span> &bull; Password: <span>admin123</span>
                </div>
                <div class="cust-link">
                    Customer? <a href="${pageContext.request.contextPath}/customer/login">
                        Customer Login &rarr;</a>
                </div>
            </div>

        </div>
    </div>

    <!-- Footer always at bottom -->
    <%@ include file="/WEB-INF/includes/footer.jspf" %>

</div><!-- /page-wrapper -->

<div id="toast-container" class="toast-container"></div>
<script src="${pageContext.request.contextPath}/js/app.js"></script>
</body>
</html>
