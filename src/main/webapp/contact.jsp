<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Contact Us — Amith Cooperative Bank</title>
    <meta name="description" content="Contact Amith Cooperative Bank. Branch address, working hours, IFSC code, customer care number.">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css?v=2">
    <style>
        /* SF font for all headings */
        .contact-page { min-height: 100vh; background: var(--bg-deep); padding: 0; display: flex; flex-direction: column; }

        /* ── Hero Banner ── */
        .contact-hero {
            background: var(--bg-deep);
            border-bottom: 1px solid rgba(212,175,55,0.3);
            padding: 40px 40px 30px;
            display: flex; align-items: center; gap: 24px; flex-wrap: wrap;
            position: relative; overflow: hidden;
        }
        .contact-hero::before {
            content: ''; position: absolute; inset: 0;
            background: radial-gradient(ellipse at 70% 50%, rgba(244,58,9,0.06) 0%, transparent 70%);
        }
        .hero-logo { display: flex; align-items: center; gap: 20px; z-index: 1; }
        .hero-logo img { width: 72px; height: 72px; border-radius: 12px; }
        .hero-bank-title {
            font-family: -apple-system, BlinkMacSystemFont, 'SF Pro Display', 'Helvetica Neue', sans-serif;
            font-size: 28px; font-weight: 700; letter-spacing: -0.5px;
            background: linear-gradient(135deg, #d4af37 0%, #f5e27a 50%, #d4af37 100%);
            -webkit-background-clip: text; -webkit-text-fill-color: transparent;
            background-clip: text; line-height: 1.2;
        }
        .hero-bank-sub {
            font-size: 13px; color: rgba(255,255,255,0.55); letter-spacing: 2px;
            text-transform: uppercase; margin-top: 3px;
        }
        .hero-nav { margin-left: auto; display: flex; gap: 10px; z-index: 1; }
        .hero-nav a {
            padding: 8px 16px; border-radius: 8px; font-size: 13px; font-weight: 500;
            color: rgba(255,255,255,0.7); border: 1px solid rgba(255,255,255,0.12);
            transition: all 0.2s; text-decoration: none;
        }
        .hero-nav a:hover { border-color: rgba(212,175,55,0.5); color: #d4af37; }

        /* ── Content area ── */
        .contact-content {
            flex: 1; padding: 40px; max-width: 1100px; margin: 0 auto; width: 100%; box-sizing: border-box;
        }

        /* ── Info Cards ── */
        .info-grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(300px, 1fr));
            gap: 20px; margin-bottom: 36px;
        }
        .info-card {
            background: var(--bg-card);
            border: 1px solid var(--border);
            border-radius: var(--radius-lg);
            padding: 28px;
            transition: var(--transition);
            position: relative; overflow: hidden;
        }
        .info-card::before {
            content: ''; position: absolute; top: 0; left: 0; right: 0; height: 3px;
            background: linear-gradient(90deg, #d4af37, #f5e27a);
        }
        .info-card:hover { border-color: rgba(212,175,55,0.3); transform: translateY(-2px); }
        .info-card-icon { font-size: 32px; margin-bottom: 14px; }
        .info-card-title {
            font-size: 13px; font-weight: 700; letter-spacing: 1.5px; text-transform: uppercase;
            color: #d4af37; margin-bottom: 12px;
        }
        .info-card-content { color: var(--text-secondary); line-height: 1.7; }
        .info-card-content strong { color: var(--text-primary); }
        .info-card-content a { color: #d4af37; text-decoration: none; font-weight: 600; }
        .info-card-content a:hover { text-decoration: underline; }

        /* ── Working hours table ── */
        .hours-table { width: 100%; border-collapse: collapse; }
        .hours-table td { padding: 7px 0; font-size: 13.5px; color: var(--text-secondary); }
        .hours-table td:first-child { font-weight: 600; color: var(--text-primary); width: 40%; }
        .hours-table td .time { color: #d4af37; font-weight: 700; }

        /* ── Map embed placeholder ── */
        .map-card {
            background: var(--bg-card); border: 1px solid var(--border);
            border-radius: var(--radius-lg); overflow: hidden; margin-bottom: 36px;
        }
        .map-card-header {
            padding: 18px 24px; border-bottom: 1px solid var(--border);
            display: flex; align-items: center; gap: 10px;
        }
        .map-card-title { font-weight: 700; color: var(--text-primary); }
        .map-placeholder {
            background: rgba(255,183,102,0.08); padding: 30px 24px;
            display: flex; align-items: center; gap: 16px;
        }
        .map-pin-area { font-size: 40px; }
        .map-addr { color: var(--text-secondary); line-height: 1.7; }
        .map-addr strong { color: var(--text-primary); display: block; font-size: 15px; margin-bottom: 4px; }
        .map-open-btn {
            margin-left: auto; padding: 10px 20px; background: linear-gradient(135deg,var(--accent-orange),var(--accent-grandpa));
            color: #0a0f1e; font-weight: 700; font-size: 13px; border-radius: 8px;
            text-decoration: none; white-space: nowrap; transition: opacity 0.2s;
        }
        .map-open-btn:hover { opacity: 0.85; }

        /* ── CTA strip ── */
        .cta-strip {
            background: linear-gradient(135deg, rgba(255,183,102,0.15), rgba(255,183,102,0.05));
            border: 1px solid rgba(212,175,55,0.2); border-radius: var(--radius-lg);
            padding: 28px 32px; display: flex; align-items: center; gap: 24px;
            flex-wrap: wrap; margin-bottom: 36px;
        }
        .cta-strip-text h3 { color: #d4af37; margin: 0 0 4px; font-size: 18px; }
        .cta-strip-text p { color: var(--text-muted); margin: 0; font-size: 13px; }
        .cta-strip-actions { margin-left: auto; display: flex; gap: 10px; }
        .btn-gold {
            padding: 11px 22px; background: linear-gradient(135deg,var(--accent-orange),var(--accent-grandpa));
            color: #0a0f1e; font-weight: 700; font-size: 13px; border-radius: 9px;
            text-decoration: none; transition: opacity 0.2s;
        }
        .btn-gold:hover { opacity: 0.85; }
    </style>
</head>
<body class="contact-page">

<!-- ── Hero Header ─────────────────────────────────────────── -->
<header class="contact-hero">
    <div class="hero-logo">
        <img src="${pageContext.request.contextPath}/images/bank-logo.png" alt="Amith Cooperative Bank">
        <div>
            <div class="hero-bank-title">AMITH COOPERATIVE BANK</div>
            <div class="hero-bank-sub">Davanagere, Karnataka · Est. Since Inception</div>
        </div>
    </div>
    <nav class="hero-nav">
        <a href="${pageContext.request.contextPath}/customer/login">Customer Login</a>
        <a href="${pageContext.request.contextPath}/customer/register">Open Account</a>
        <a href="${pageContext.request.contextPath}/login">Admin</a>
    </nav>
</header>

<!-- ── Main Content ────────────────────────────────────────── -->
<div class="contact-content">

    <h1 style="font-family:-apple-system,BlinkMacSystemFont,'SF Pro Display','Helvetica Neue',sans-serif;
               font-size:30px;font-weight:700;color:var(--text-primary);margin:0 0 8px;">
        Contact &amp; Branch Information
    </h1>
    <p style="color:var(--text-muted);margin:0 0 32px;">
        We're here to help. Reach us during working hours or visit our branch.
    </p>

    <!-- CTA strip -->
    <div class="cta-strip">
        <div class="cta-strip-text">
            <h3>📞 Need Immediate Help?</h3>
            <p>Call our customer care or toll-free number — available Mon–Sat during branch hours</p>
        </div>
        <div class="cta-strip-actions">
            <a href="tel:9740537899" class="btn-gold">📞 9740537899</a>
            <a href="tel:18001080" class="btn-gold" style="background:var(--gradient-primary);color:#fff;">☎️ 1800-108-0</a>
        </div>
    </div>

    <!-- Info cards -->
    <div class="info-grid">

        <!-- Phone / Contact -->
        <div class="info-card">
            <div class="info-card-icon">📞</div>
            <div class="info-card-title">Customer Care</div>
            <div class="info-card-content">
                <p style="margin:0 0 8px;">
                    <strong>Primary:</strong> <a href="tel:9740537899">9740537899</a>
                </p>
                <p style="margin:0 0 8px;">
                    <strong>Toll Free:</strong> <a href="tel:18001080">1800-108-0</a>
                </p>
                <p style="margin:0;font-size:12px;color:var(--text-muted);">Available Mon–Sat during working hours</p>
            </div>
        </div>

        <!-- IFSC / Banking details -->
        <div class="info-card">
            <div class="info-card-icon">🏦</div>
            <div class="info-card-title">Banking Details</div>
            <div class="info-card-content">
                <p style="margin:0 0 8px;">
                    <strong>Bank Name:</strong> Amith Cooperative Bank
                </p>
                <p style="margin:0 0 8px;">
                    <strong>IFSC Code:</strong>
                    <code style="background:rgba(255,183,102,0.2);padding:2px 8px;border-radius:4px;
                                 color:var(--accent-orange);font-size:13px;letter-spacing:1px;">AMIT0000613</code>
                </p>
                <p style="margin:0;font-size:12px;color:var(--text-muted);">
                    Use IFSC for NEFT/RTGS/IMPS transfers
                </p>
            </div>
        </div>

        <!-- Working Hours -->
        <div class="info-card">
            <div class="info-card-icon">🕐</div>
            <div class="info-card-title">Working Hours</div>
            <div class="info-card-content">
                <table class="hours-table">
                    <tr>
                        <td>Branch (Mon–Sat):</td>
                        <td><span class="time">9:30 AM – 3:00 PM</span></td>
                    </tr>
                    <tr>
                        <td>Cash (Mon–Sat):</td>
                        <td><span class="time">9:30 AM – 2:00 PM</span></td>
                    </tr>
                    <tr>
                        <td>Closed:</td>
                        <td style="color:#f59e0b;">2nd &amp; 4th Saturday</td>
                    </tr>
                    <tr>
                        <td>Sunday:</td>
                        <td style="color:#f43f5e;">Closed</td>
                    </tr>
                </table>
            </div>
        </div>

    </div>

    <!-- Branch Address Map Card -->
    <div class="map-card">
        <div class="map-card-header">
            <span style="font-size:20px;">📍</span>
            <span class="map-card-title">Branch Address</span>
        </div>
        <div class="map-placeholder">
            <div class="map-pin-area">🏛️</div>
            <div class="map-addr">
                <strong>Amith Cooperative Bank — Davanagere Branch</strong>
                Door No. 500/A1, Shree Towers, College Hadadi Road, opp. DRR Polytechnic,<br>
                Shrinivaasa Nagara, Davanagere, Karnataka 577005<br>
                <span style="font-size:12px;color:var(--text-muted);margin-top:4px;display:block;">
                    ICICI Bank Branch, Davangere, Karnataka
                </span>
            </div>
            <a href="https://maps.google.com/?q=Amith+Cooperative+Bank+Davanagere+Karnataka"
               target="_blank" class="map-open-btn">
                📍 Open in Maps
            </a>
        </div>
    </div>

    <!-- Services Notice -->
    <div class="info-grid">
        <div class="info-card">
            <div class="info-card-icon">🔒</div>
            <div class="info-card-title">Online Services</div>
            <div class="info-card-content">
                <ul style="margin:0;padding-left:18px;line-height:2;">
                    <li>Apply for account online</li>
                    <li>View transaction history</li>
                    <li>Credit / Debit via UPI, NEFT, RTGS</li>
                    <li>Admin-approved account opening</li>
                </ul>
            </div>
        </div>
        <div class="info-card">
            <div class="info-card-icon">📋</div>
            <div class="info-card-title">Documents Needed</div>
            <div class="info-card-content">
                <ul style="margin:0;padding-left:18px;line-height:2;">
                    <li>PAN Card (mandatory)</li>
                    <li>Aadhaar Card</li>
                    <li>Passport size photo</li>
                    <li>Address proof</li>
                </ul>
            </div>
        </div>
        <div class="info-card">
            <div class="info-card-icon">💡</div>
            <div class="info-card-title">Account Types</div>
            <div class="info-card-content">
                <ul style="margin:0;padding-left:18px;line-height:2;">
                    <li>💰 Savings Account</li>
                    <li>💳 Current Account</li>
                    <li>🎓 Student Account (zero balance)</li>
                    <li>📈 Fixed Deposit</li>
                </ul>
            </div>
        </div>
    </div>

</div>

<%@ include file="/WEB-INF/includes/footer.jspf" %>

<div id="toast-container" class="toast-container"></div>
<script src="${pageContext.request.contextPath}/js/app.js"></script>
</body>
</html>
