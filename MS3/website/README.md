# Milestone 3 — Local Business Delivery website

React + Vite + Tailwind (frontend) · Node.js + Express (backend) · SQL Server via mssql / msnodesqlv8.

## Run it

**1. Database**
1. In SQL Server, run the **given** script (`MS3_Database_Solution_2.sql`), then `seed_data.sql`.
2. It creates the database `LocalDeliveryMarketplace_Team_00`, which is already the default in `.env.example`.

**2. Backend** (terminal 1)
```bash
cd backend
cp .env.example .env      # Windows: copy .env.example .env
# edit .env: DB_NAME, and DB_AUTH (windows on a Windows PC, sql on a Mac)
npm install
npm run dev               # http://localhost:5050
```
Open http://localhost:5050/api/health — it should say `"database": "connected"`.

**3. Frontend** (terminal 2)
```bash
cd frontend
npm install
npm run dev               # http://localhost:5173
```
Log in as admin: **mona.hassan / Pass@001** (Super Admin from the seed data).

**On a Mac:** Windows Authentication does not work. Run SQL Server in Docker
(`mcr.microsoft.com/mssql/server:2022-latest`), set `DB_AUTH=sql`, `DB_USER=sa` and `DB_PASSWORD` in `.env`.

## Calling the database

Every route uses `callDb(name, args)` from `backend/dbCall.js`, with the parameter names
exactly as in the given script (without `@`):

```js
const r = await callDb('Issue_Voucher', { customer_id, promo_code, is_percentage, amount, expiry_date, admin_id });
r.returnValue  // procedure RETURN code -> messageFor('issueVoucher', r.returnValue, {...})
r.rows         // table function / view rows
r.value        // scalar function result (e.g. AdminLoginValidation -> true/false)
```
If a parameter is missing, the backend log says which one and lists the real ones.

## Project layout

```
backend/
  server.js                  Express app, sessions, mounts all routers
  db.js                      connection pool (Windows Auth or SQL login)
  dbCall.js                  calls any M2 procedure / function / view by name
  messages.js                return code -> message for the user (3.1a)
  requireAdmin.js            admin-only and Super Admin–only checks
  routes/auth.js             login (all 4 user types), logout, who am I
  routes/student2.admin.js   Student 2 API (/api/admin/...)
frontend/src/
  main.jsx, App.jsx          router: start page, logins, admin area, placeholders
  auth.jsx                   who is signed in; pages only for their user type
  pages/                     StartPage, LoginPage, ComingSoon (placeholder)
  admin/                     AdminLayout (menu + Log out), AdminHome (3.2a + 3.3a)
  student2/                  Student 2 pages, components and helpers
```

## Student 2 features

| Spec | Page | Endpoint | Calls |
|---|---|---|---|
| 3.2e | Vouchers | `GET /customers`, `GET /vouchers/active`, `POST /vouchers` | h_CustomerList, ActiveVouchers, Issue_Voucher |
| 3.2f | Blacklist | `GET /blacklist`, `POST /blacklist`, `DELETE /blacklist/:id` | h_BlacklistedCustomers, Blacklist_Customer, Lift_Customer_Blacklist |
| 3.3a | Admin home | `GET /dashboard` | Platform_Health_Snapshot, Reconcile_Order_Totals |
| 3.3b | Zones | `GET /zones`, `POST /zones`, `PATCH /zones/:id/fee` | h_ZoneList, Create_Zone, Update_Zone_Fee |
| 3.3c | Zone comparison | `GET /reports/zones?from&to` | BusinessesPerZone, ZoneDeliveryPerformance, ZoneOrderReport |
| 3.3d | Revenue | `GET /reports/revenue?date` | Daily_Revenue_Report |
| 3.3e | Riders | `GET /reports/riders?from&to` | TopRiders, RiderPerformanceSummary |
| 3.3f | Market | `GET /reports/market` | TopSellingProducts, BusinessRatingsSummary |

## Adding a teammate's part

- **Backend:** put their router in `backend/routes/` and mount it in `server.js` (the lines are there, commented).
  Use `callDb('Procedure_Name', { ...args })` and `messageFor()` so every page behaves the same way.
- **Login already works for all four user types** (`routes/auth.js`). Protect a router with
  `router.use(requireUser('customer'))` from `requireAdmin.js`, then use `req.user.id` — never an ID from the browser (3.1d).
  Registration pages are still to do.
- **Frontend:** replace the `ComingSoon` routes in `App.jsx` with their pages, add admin pages to `ADMIN_MENU`.
  Reuse `student2/components/ui.jsx` (Card, DataTable, Alert, ConfirmDialog…) so the design stays consistent.

## Submission (Thursday 3 Dec 2026, 11:59 PM)

Zip as `Team_XX.zip`: source code **without** `node_modules`, `dist` and `.env`, plus `Team_XX.sql`
only if someone added SQL helpers (it must run after the given script and `seed_data.sql`).
