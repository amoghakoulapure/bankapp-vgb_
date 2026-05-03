<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Create Account — Amith Cooperative Bank</title>
    <meta name="description" content="Open a new bank account with Amith Cooperative Bank.">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css?v=2">
    <style>
        /* ── Page wrapper: footer at bottom always ── */
        .page-wrapper { display:flex; flex-direction:column; min-height:100vh; }
        .page-center  {
            flex: 1;
            display: flex; align-items: flex-start; justify-content: center;
            padding: 48px 20px 40px;
            position: relative; z-index: 1;
        }

        /* ── Top bank identity bar ── */
        .top-bar { display:flex; align-items:center; gap:14px; margin-bottom:24px; }
        .top-bar img {
            width: 52px; height: 52px; border-radius: 12px; object-fit: cover;
            box-shadow: 0 4px 18px rgba(212,175,55,.3); flex-shrink: 0;
        }
        .bank-title {
            font-family: -apple-system, BlinkMacSystemFont, 'SF Pro Display', 'Helvetica Neue', sans-serif;
            font-size: 16px; font-weight: 800; letter-spacing: .5px;
            background: linear-gradient(135deg, var(--accent-orange) 0%, var(--accent-grandpa) 100%);
            -webkit-background-clip: text; -webkit-text-fill-color: transparent;
            background-clip: text; line-height: 1.2;
        }
        .bank-sub { font-size: 10px; color: var(--text-muted); text-transform: uppercase; letter-spacing: .5px; }

        /* ── Card ── */
        .reg-card {
            width: 100%; max-width: 520px;
            background: #ffffff;
            border: 1px solid var(--border);
            border-radius: 22px;
            padding: 34px 36px 28px;
            box-shadow: var(--shadow-float);
            animation: fadeInUp .45s ease;
            position: relative; overflow: hidden;
            box-sizing: border-box;
        }
        .reg-card::before {
            content: ''; position: absolute; top: 0; left: 0; right: 0; height: 3px;
            background: var(--gradient-primary);
        }
        .card-title { font-size: 20px; font-weight: 800; color: var(--text-primary); letter-spacing: -.5px; margin-bottom: 3px; }
        .card-sub   { font-size: 13px; color: var(--text-muted); margin-bottom: 24px; }

        /* ── Form grid: 2-col, both inputs stay aligned ── */
        .reg-grid {
            display: grid;
            grid-template-columns: 1fr 1fr;
            gap: 14px 16px;
            box-sizing: border-box;
        }
        .reg-grid .full { grid-column: 1 / -1; }

        /* Ensure every input in the grid never overflows */
        .reg-grid > * { min-width: 0; box-sizing: border-box; }

        .fl { font-size: 11px; font-weight: 700; letter-spacing: 1px; text-transform: uppercase; color: var(--text-muted); display: block; margin-bottom: 6px; }
        .fc {
            padding: 11px 14px; border-radius: 10px;
            background: #f8fafc;
            border: 1px solid var(--border);
            color: var(--text-primary); font-size: 14px;
            transition: all .2s; width: 100%; box-sizing: border-box; font-family: inherit;
        }
        .fc:focus { outline: none; background: #ffffff; border-color: var(--accent-orange); box-shadow: 0 0 0 3px rgba(244,58,9,.12); }
        .fc::placeholder { color: var(--text-muted); }

        /* Password wrapper */
        .pw-wrap { position: relative; }
        .pw-wrap .fc { padding-right: 44px; }
        .pw-toggle {
            position: absolute; right: 12px; top: 50%; transform: translateY(-50%);
            background: none; border: none; cursor: pointer; color: #475569;
            font-size: 16px; padding: 0; line-height: 1;
        }

        /* Submit */
        .btn-create {
            width: 100%; padding: 13px; margin-top: 20px;
            border-radius: 10px; border: none; cursor: pointer;
            background: var(--gradient-primary);
            color: #fff; font-size: 15px; font-weight: 700;
            font-family: inherit; letter-spacing: .3px;
            box-shadow: 0 4px 18px rgba(244,58,9,.25);
            transition: all .2s;
        }
        .btn-create:hover { transform: translateY(-1px); box-shadow: 0 6px 24px rgba(244,58,9,.4); }

        /* Sign-in link */
        .signin-link { text-align: center; margin-top: 16px; font-size: 13px; color: var(--text-muted); }
        .signin-link a { color: var(--accent-orange); font-weight: 600; text-decoration: none; }
    </style>
</head>
<body>

<div class="page-wrapper">
    <div class="page-center">
        <div style="width:100%;max-width:520px;">

            <!-- Bank identity -->
            <div class="top-bar">
                <img src="${pageContext.request.contextPath}/images/bank-logo.png"
                     alt="Amith Cooperative Bank">
                <div>
                    <div class="bank-title">AMITH COOPERATIVE BANK</div>
                    <div class="bank-sub">New Account Application &bull; Davanagere, KA</div>
                </div>
            </div>

            <!-- Card -->
            <div class="reg-card">
                <div class="card-title">Create your account</div>
                <div class="card-sub">Fill in the details below to get started</div>

                <% if (request.getAttribute("errorMsg") != null) { %>
                <div class="alert alert-error" style="margin-bottom:18px;">
                    &#9888;&nbsp;<%= request.getAttribute("errorMsg") %>
                </div>
                <% } %>

                <form method="POST" action="${pageContext.request.contextPath}/customer/register">
                    <div class="reg-grid">

                        <!-- Full name — full width -->
                        <div class="full">
                            <label class="fl" for="fullName">Full Name *</label>
                            <input id="fullName" type="text" name="fullName" class="fc"
                                   placeholder="As on PAN card" required
                                   value="<%= request.getAttribute("fullName") != null ? request.getAttribute("fullName") : "" %>">
                        </div>

                        <!-- Email -->
                        <div>
                            <label class="fl" for="reg-email">Email *</label>
                            <input id="reg-email" type="email" name="email" class="fc"
                                   placeholder="you@email.com" required
                                   value="<%= request.getAttribute("email") != null ? request.getAttribute("email") : "" %>">
                        </div>

                        <!-- Phone -->
                        <div>
                            <label class="fl" for="reg-phone">Phone *</label>
                            <input id="reg-phone" type="tel" name="phone" class="fc"
                                   placeholder="10-digit mobile" required
                                   value="<%= request.getAttribute("phone") != null ? request.getAttribute("phone") : "" %>">
                        </div>

                        <!-- PAN — full width -->
                        <div class="full">
                            <label class="fl" for="reg-pan">PAN Number *</label>
                            <input id="reg-pan" type="text" name="pan" class="fc"
                                   placeholder="e.g. ABCDE1234F" required maxlength="10"
                                   style="text-transform:uppercase;"
                                   value="<%= request.getAttribute("pan") != null ? request.getAttribute("pan") : "" %>">
                        </div>

                        <!-- Password -->
                        <div>
                            <label class="fl" for="reg-pass">Password *</label>
                            <div class="pw-wrap">
                                <input id="reg-pass" type="password" name="password" class="fc"
                                       placeholder="Min. 6 chars" required minlength="6">
                                <button type="button" class="pw-toggle"
                                    onclick="var p=document.getElementById('reg-pass');p.type=p.type==='password'?'text':'password';this.textContent=p.type==='password'?'&#128065;':'&#128064;';">&#128065;</button>
                            </div>
                        </div>

                        <!-- Confirm password -->
                        <div>
                            <label class="fl" for="reg-confirm">Confirm *</label>
                            <div class="pw-wrap">
                                <input id="reg-confirm" type="password" name="confirmPassword" class="fc"
                                       placeholder="Re-enter" required>
                                <button type="button" class="pw-toggle"
                                    onclick="var p=document.getElementById('reg-confirm');p.type=p.type==='password'?'text':'password';this.textContent=p.type==='password'?'&#128065;':'&#128064;';">&#128065;</button>
                            </div>
                        </div>

                    </div><!-- /.reg-grid -->

                    <button id="register-btn" type="submit" class="btn-create">
                        &#10003;&nbsp; Create My Account
                    </button>
                </form>

                <div class="signin-link">
                    Already have an account?
                    <a href="${pageContext.request.contextPath}/customer/login">Sign In &rarr;</a>
                </div>
            </div>

        </div>
    </div>

    <%@ include file="/WEB-INF/includes/footer.jspf" %>
</div><!-- /page-wrapper -->

<div id="toast-container" class="toast-container"></div>
<script src="${pageContext.request.contextPath}/js/app.js"></script>
</body>
</html>
