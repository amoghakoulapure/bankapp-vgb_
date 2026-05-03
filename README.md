# 🏦 Amith Cooperative Bank — Web Application

A full-stack **Bank Account Management System** built with Java EE (Jakarta EE), featuring dual portals for **Administrators** and **Customers**, BCrypt-secured authentication, atomic fund transfers, and a modern light-theme UI.

| Layer | Technology |
|---|---|
| **Server** | Apache Tomcat 11 |
| **Controllers** | Jakarta Servlets (Java 21) |
| **Views** | JSP 3.1 |
| **Database** | PostgreSQL via Supabase (JDBC) |
| **Build** | Maven |
| **Auth** | BCrypt (jBCrypt 0.4) |
| **Frontend** | Vanilla CSS + JavaScript |

---

## ✨ Features

### 👨‍💼 Admin Portal (`/login`)
- Dashboard with total accounts, balance, and recent transactions
- Full Account CRUD (Create, Read, Update, Delete)
- Credit / Debit transactions with payment mode selection (UPI, NEFT, RTGS, IMPS, Cash…)
- **Fund Transfer** — transfers between accounts with admin password confirmation
- Account application review (Approve / Reject) with auto-generated 12-digit account numbers
- Contact & Branch info page

### 👤 Customer Portal (`/customer/login`)
- Secure registration & BCrypt-hashed login
- Dashboard with **live balance**, transaction history, and account overview
- **Transfer Money** — NEFT/RTGS/IMPS/UPI transfers with login password re-verification
- Apply for a bank account (savings / current / fixed)
- Application status tracking
- IFSC pre-filled as `AMIT0000613` (editable for external transfers)

---

## 🚀 Quick Start (Mac)

### Step 1 — Clone & Open

```bash
git clone https://github.com/YOUR_USERNAME/BankApp.git
cd BankApp
```

### Step 2 — Set up the database (Supabase)

1. Create a free project at [supabase.com](https://supabase.com)
2. Open the **SQL Editor** and run each migration in order:

```
db/init.sql          ← base tables (accounts, transactions)
db/migrate_v2.sql    ← users + account_applications
db/migrate_v3.sql    ← payment_mode column
db/migrate_v4.sql    ← reference_number column
db/migrate_v5.sql    ← additional indexes
db/migrate_v6.sql    ← account_applications extended fields
db/migrate_v7.sql    ← fund transfer columns (beneficiary_*)
```

### Step 3 — Configure credentials

Create `src/main/resources/db.properties`:

```properties
# Supabase → Project Settings → Database → JDBC URI
db.url=jdbc:postgresql://db.YOUR_PROJECT_REF.supabase.co:5432/postgres?sslmode=require
db.user=postgres
db.password=YOUR_SUPABASE_DB_PASSWORD
```

> ⚠️ This file is in `.gitignore` — it will **never** be committed.

### Step 4 — Build & Run

```bash
chmod +x setup.sh && ./setup.sh
```

Or manually:

```bash
mvn clean package
cp target/BankApp.war /usr/local/tomcat11/webapps/
/usr/local/tomcat11/bin/startup.sh
```

### Step 5 — Open the app

| Portal | URL | Credentials |
|---|---|---|
| **Admin** | http://localhost:8080/BankApp/login | `admin` / `admin123` |
| **Customer** | http://localhost:8080/BankApp/customer/login | Register first, or use Supabase to insert a user |

---

## 🛑 Stop Tomcat

```bash
/usr/local/tomcat11/bin/shutdown.sh
```

---

## 📁 Project Structure

```
BankApp/
├── pom.xml                              ← Maven build config
├── setup.sh                             ← One-command Mac setup
├── db/
│   ├── init.sql                         ← Base schema
│   ├── migrate_v2.sql → migrate_v7.sql  ← Versioned migrations
├── src/main/
│   ├── java/com/bankapp/
│   │   ├── model/                       ← Account, Transaction, User, AccountApplication
│   │   ├── dao/                         ← DBConnection, AccountDAO, TransactionDAO, UserDAO, AccountApplicationDAO
│   │   └── servlet/                     ← All Servlet controllers
│   ├── resources/
│   │   └── db.properties               ← 🔒 Gitignored — add your own
│   └── webapp/
│       ├── WEB-INF/
│       │   ├── web.xml                  ← Servlet URL mappings
│       │   └── includes/footer.jspf
│       ├── css/style.css                ← Design system (light theme)
│       ├── js/app.js
│       ├── login.jsp                    ← Admin login
│       ├── dashboard.jsp
│       ├── accounts.jsp / account-form.jsp
│       ├── transactions.jsp
│       ├── transfer.jsp                 ← Admin fund transfer
│       ├── customer-login.jsp
│       ├── customer-register.jsp
│       ├── customer-dashboard.jsp       ← Balance + transactions + transfer
│       ├── customer-transfer.jsp        ← Customer fund transfer
│       └── admin-applications.jsp
```

---

## 🌐 URL Routes

### Admin
| URL | Description |
|---|---|
| `/BankApp/login` | Admin login |
| `/BankApp/dashboard` | Stats overview |
| `/BankApp/accounts` | Manage accounts |
| `/BankApp/transactions?accountId=X` | Transactions for account |
| `/BankApp/transfer` | Fund transfer |
| `/BankApp/admin/applications` | Review customer applications |

### Customer
| URL | Description |
|---|---|
| `/BankApp/customer/login` | Customer login |
| `/BankApp/customer/register` | Register |
| `/BankApp/customer/dashboard` | Balance, transactions, account info |
| `/BankApp/customer/transfer` | Transfer money |
| `/BankApp/customer/apply` | Apply for account |

---

## 🗄️ Database Schema (v7)

| Table | Purpose |
|---|---|
| `accounts` | Bank account records (number, holder, balance, type) |
| `transactions` | All credit/debit/transfer entries with reference numbers |
| `users` | Customer portal login credentials (BCrypt hashed passwords) |
| `account_applications` | Applications submitted by customers, reviewed by admin |

---

## 🔒 Security

- Customer passwords hashed with **BCrypt** (cost factor 12)
- **Password re-verification** required before any fund transfer executes
- Source account **ownership check** — customers can only transfer from their own accounts
- `db.properties` permanently **gitignored** — credentials never committed
- Session timeout: **30 minutes**

---

## 📋 Feature Checklist

- [x] Admin login / logout
- [x] Account CRUD + search
- [x] Credit / Debit transactions with payment mode
- [x] Fund transfer (internal + external) with atomic DB transaction
- [x] Transaction history with reference numbers
- [x] Customer registration + BCrypt login
- [x] Customer dashboard — balance, transactions, account info
- [x] Customer fund transfer with password re-verification
- [x] Account application workflow (apply → admin review → auto account creation)
- [x] Dashboard stats (total accounts, balance, transactions)
- [x] Maven WAR build + Tomcat 11 deployment

---

## 🛠️ Tech Stack

| | |
|---|---|
| Java | 21 (LTS) |
| Jakarta Servlet API | 6.0.0 |
| JSP | 3.1.0 |
| PostgreSQL JDBC | 42.7.3 |
| jBCrypt | 0.4 |
| Maven | 3.x |
| Apache Tomcat | 11.0.21 |
| Supabase | PostgreSQL host |

---

*Amith Cooperative Bank · BankApp v7*
