<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Customer Login — Amith Cooperative Bank</title>
    <meta name="description" content="Customer login portal for Amith Cooperative Bank.">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css?v=2">
    <style>
        .page-wrapper{display:flex;flex-direction:column;min-height:100vh;}
        .page-center{flex:1;display:flex;align-items:center;justify-content:center;padding:48px 20px 40px;position:relative;z-index:1;}
        .top-bar{display:flex;align-items:center;gap:12px;justify-content:center;margin-bottom:24px;}
        .top-bar img{width:48px;height:48px;border-radius:10px;object-fit:cover;box-shadow:0 4px 16px rgba(244,58,9,.25);}
        .bank-nm{font-family:-apple-system,BlinkMacSystemFont,'SF Pro Display','Helvetica Neue',sans-serif;font-size:15px;font-weight:800;letter-spacing:.5px;background:linear-gradient(135deg,var(--accent-orange),var(--accent-grandpa));-webkit-background-clip:text;-webkit-text-fill-color:transparent;background-clip:text;line-height:1.2;}
        .bank-sub{font-size:10px;color:var(--text-muted);letter-spacing:.5px;text-transform:uppercase;}
        .card-v2{width:100%;max-width:390px;background:#ffffff;border:1px solid var(--border);border-radius:22px;padding:32px 32px 26px;box-shadow:var(--shadow-float);animation:fadeInUp .45s ease;position:relative;overflow:hidden;}
        .card-v2::before{content:'';position:absolute;top:0;left:0;right:0;height:3px;background:var(--gradient-primary);}
        .ct{font-size:21px;font-weight:800;color:var(--text-primary);letter-spacing:-.5px;margin-bottom:3px;}
        .cs{font-size:13px;color:var(--text-muted);margin-bottom:22px;}
        .fg{display:flex;flex-direction:column;gap:6px;margin-bottom:14px;}
        .fl{font-size:11px;font-weight:700;letter-spacing:1px;text-transform:uppercase;color:var(--text-muted);}
        .fc{padding:11px 14px;border-radius:10px;background:#f8fafc;border:1px solid var(--border);color:var(--text-primary);font-size:14px;transition:all .2s;width:100%;box-sizing:border-box;font-family:inherit;}
        .fc:focus{outline:none;background:#ffffff;border-color:var(--accent-orange);box-shadow:0 0 0 3px rgba(244,58,9,.12);}
        .fc::placeholder{color:var(--text-muted);}
        .pw{position:relative;}
        .pw .fc{padding-right:44px;}
        .pt{position:absolute;right:12px;top:50%;transform:translateY(-50%);background:none;border:none;cursor:pointer;color:#475569;font-size:16px;padding:0;line-height:1;}
        .bs{width:100%;padding:12px;margin-top:6px;border-radius:10px;border:none;cursor:pointer;background:var(--gradient-primary);color:#fff;font-size:14px;font-weight:700;font-family:inherit;box-shadow:0 4px 16px rgba(244,58,9,.25);transition:all .2s;}
        .bs:hover{transform:translateY(-1px);box-shadow:0 6px 20px rgba(244,58,9,.35);}
        .div{display:flex;align-items:center;gap:10px;margin:16px 0;color:var(--text-muted);font-size:11px;}
        .div::before,.div::after{content:'';flex:1;height:1px;background:var(--border);}
        .bg2{width:100%;padding:11px;border-radius:10px;border:1px solid var(--border);background:#f8fafc;color:var(--text-secondary);font-size:13px;font-weight:600;cursor:pointer;font-family:inherit;text-align:center;display:block;text-decoration:none;box-sizing:border-box;transition:all .2s;}
        .bg2:hover{border-color:rgba(255,183,102,.5);color:var(--accent-orange);}
        .ps{text-align:center;margin-top:14px;font-size:12px;color:var(--text-muted);}
        .ps a{color:var(--accent-orange);font-weight:600;text-decoration:none;}
    </style>
</head>
<body>
<div class="page-wrapper">
    <div class="page-center">
        <div style="width:100%;max-width:390px;">

            <div class="top-bar">
                <img src="${pageContext.request.contextPath}/images/bank-logo.png" alt="Amith Cooperative Bank">
                <div>
                    <div class="bank-nm">AMITH COOPERATIVE BANK</div>
                    <div class="bank-sub">Customer Portal &bull; Davanagere, KA</div>
                </div>
            </div>

            <div class="card-v2">
                <div class="ct">Welcome back</div>
                <div class="cs">Sign in to your customer account</div>

                <% if ("registered".equals(request.getParameter("msg"))) { %>
                <div class="alert alert-success" style="margin-bottom:14px;">&#10003;&nbsp;Account created! You can now log in.</div>
                <% } %>
                <% if ("loggedout".equals(request.getParameter("msg"))) { %>
                <div class="alert alert-info" style="margin-bottom:14px;">You have been logged out.</div>
                <% } %>
                <% if (request.getAttribute("errorMsg") != null) { %>
                <div class="alert alert-error" style="margin-bottom:14px;">&#9888;&nbsp;<%= request.getAttribute("errorMsg") %></div>
                <% } %>

                <form method="POST" action="${pageContext.request.contextPath}/customer/login">
                    <div class="fg">
                        <label class="fl" for="email">Email Address</label>
                        <input id="email" type="email" name="email" class="fc"
                               placeholder="your@email.com" autocomplete="email" required>
                    </div>
                    <div class="fg">
                        <label class="fl" for="password">Password</label>
                        <div class="pw">
                            <input id="password" type="password" name="password" class="fc"
                                   placeholder="Your password" autocomplete="current-password" required>
                            <button type="button" class="pt"
                                onclick="var p=document.getElementById('password');p.type=p.type==='password'?'text':'password';this.textContent=p.type==='password'?'&#128065;':'&#128064;';">&#128065;</button>
                        </div>
                    </div>
                    <button id="customer-login-btn" type="submit" class="bs">Sign In &rarr;</button>
                </form>

                <div class="div">OR</div>

                <a href="${pageContext.request.contextPath}/customer/register" class="bg2">
                    &#10022;&nbsp; Create New Customer Account
                </a>

                <div class="ps">
                    Admin? <a href="${pageContext.request.contextPath}/login">Admin Login &rarr;</a>
                </div>
            </div>
        </div>
    </div>

    <%@ include file="/WEB-INF/includes/footer.jspf" %>
</div>

<div id="toast-container" class="toast-container"></div>
<script src="${pageContext.request.contextPath}/js/app.js"></script>
</body>
</html>
