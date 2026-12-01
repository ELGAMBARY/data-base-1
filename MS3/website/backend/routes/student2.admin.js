// Student 2: Admin vouchers, blacklist, dashboard, zones and reports
// MS3 requirements 3.2e, 3.2f, 3.3a – 3.3f
// Mounted in server.js as: app.use('/api/admin', require('./routes/student2.admin'));
//
// Every action calls the Milestone 2 object named under "Uses" in the spec,
// with the exact parameters of the given database script. No business logic
// is rewritten here: we check the input, call the database and turn the
// return code into a message.

const express = require('express');
const { callDb } = require('../dbCall');
const { messageFor, money } = require('../messages');
const { requireAdmin, requireSuperAdmin, isSuper } = require('../requireAdmin');

const router = express.Router();
router.use(express.json());
router.use(requireAdmin);

// ---------- helpers ----------

// Runs a route and never leaks a raw SQL error to the browser (3.1a).
const safe = (fn) => async (req, res) => {
  try {
    await fn(req, res);
  } catch (err) {
    console.error(`[student2] ${req.method} ${req.originalUrl}:`, err.message);
    res.status(500).json({
      ok: false,
      message: 'Something went wrong on our side. Try again, and contact support if it keeps happening.',
    });
  }
};

function reply(res, action, code, context) {
  const c = Number(code);
  res.status(c === 0 ? 200 : 400).json({ ok: c === 0, code: c, message: messageFor(action, c, context) });
}

const bad = (res, message) => res.status(400).json({ ok: false, code: -1, message });
const isDate = (s) => /^\d{4}-\d{2}-\d{2}$/.test(s || '') && !isNaN(new Date(s));
const isNumber = (v) => v !== '' && v !== null && v !== undefined && !isNaN(Number(v));
const today = () => new Date().toLocaleDateString('en-CA'); // YYYY-MM-DD, local time

function dateRange(req, res) {
  const { from, to } = req.query;
  if (!isDate(from) || !isDate(to)) { bad(res, 'Choose both a start date and an end date.'); return null; }
  if (from > to) { bad(res, 'The start date must be on or before the end date.'); return null; }
  return { from, to };
}

async function customers() {
  return (await callDb('h_CustomerList')).rows; // customer_id, customer_name, username, email, account_status, active_zone
}
async function customerName(id) {
  const c = (await customers()).find((r) => String(r.customer_id) === String(id));
  return c ? c.customer_name : null;
}

// ---------- who am I (the UI hides Super Admin features) ----------

router.get('/me', (req, res) => res.json({ ok: true, ...req.admin, isSuper: isSuper(req.admin) }));

// ---------- 3.2e Vouchers: Issue_Voucher, ActiveVouchers ----------

router.get('/customers', safe(async (req, res) => {
  res.json({ ok: true, rows: await customers() });
}));

router.get('/vouchers/active', safe(async (req, res) => {
  const [vouchers, list] = await Promise.all([callDb('ActiveVouchers'), customers()]);
  const names = new Map(list.map((c) => [c.customer_id, c.customer_name]));
  // ActiveVouchers: voucher_id, promo_code, customer_id, is_percentage, amount, expiry_date
  res.json({
    ok: true,
    rows: vouchers.rows.map((v) => ({ ...v, customer_name: names.get(v.customer_id) || `Customer #${v.customer_id}` })),
  });
}));

router.post('/vouchers', safe(async (req, res) => {
  const { customer_id, promo_code, is_percentage, amount, expiry_date } = req.body || {};
  const code = String(promo_code || '').trim().toUpperCase();
  const percent = is_percentage === true || is_percentage === 'true' || is_percentage === 1;

  if (!customer_id) return bad(res, 'Choose the customer who gets the voucher.');
  if (!/^[A-Z0-9]{3,30}$/.test(code)) return bad(res, 'The promo code must be 3 to 30 letters or digits, with no spaces.');
  if (!isNumber(amount) || Number(amount) <= 0) return bad(res, 'The discount must be a number greater than 0.');
  if (percent && (Number(amount) < 1 || Number(amount) > 100)) return bad(res, 'A percentage discount must be between 1 and 100.');
  if (!isDate(expiry_date) || expiry_date < today()) return bad(res, 'The expiry date cannot be in the past.');

  const r = await callDb('Issue_Voucher', {
    customer_id,
    promo_code: code,
    is_percentage: percent,
    amount,
    expiry_date,
    admin_id: req.admin.id,
  });
  reply(res, 'issueVoucher', r.returnValue, {
    promo_code: code,
    discount: percent ? `${Number(amount)}% off` : `${money(amount)} off`,
    customer_name: await customerName(customer_id),
  });
}));

// ---------- 3.2f Blacklist: Blacklist_Customer, Lift_Customer_Blacklist ----------

router.get('/blacklist', safe(async (req, res) => {
  // h_BlacklistedCustomers: customer_id, customer_name, reason, admin_id, blacklisted_by
  const { rows } = await callDb('h_BlacklistedCustomers');
  res.json({ ok: true, rows: rows.map((r) => ({ ...r, can_lift: String(r.admin_id) === String(req.admin.id) })) });
}));

router.post('/blacklist', safe(async (req, res) => {
  const { customer_id, reason } = req.body || {};
  if (!customer_id) return bad(res, 'Choose the customer to blacklist.');
  if (!reason || reason.trim().length < 5) return bad(res, 'Write the reason for the blacklist (at least 5 characters).');
  if (reason.trim().length > 255) return bad(res, 'The reason can be at most 255 characters.');

  const name = await customerName(customer_id);
  const r = await callDb('Blacklist_Customer', { customer_id, admin_id: req.admin.id, reason: reason.trim() });
  reply(res, 'blacklist', r.returnValue, { customer_name: name });
}));

router.delete('/blacklist/:customerId', safe(async (req, res) => {
  const customer_id = req.params.customerId;
  const name = await customerName(customer_id);
  const r = await callDb('Lift_Customer_Blacklist', { customer_id, admin_id: req.admin.id });
  reply(res, 'liftBlacklist', r.returnValue, { customer_name: name });
}));

// ---------- 3.3a Dashboard: Platform_Health_Snapshot, Reconcile_Order_Totals ----------

router.get('/dashboard', safe(async (req, res) => {
  const [health, mismatches] = await Promise.all([
    callDb('Platform_Health_Snapshot'), // active_businesses, available_riders, orders_today, avg_delivery_time_today, low_ratings_today
    callDb('Reconcile_Order_Totals'),   // order_id, expected_total, order_total, payment_amount
  ]);
  res.json({ ok: true, health: health.rows[0] || {}, mismatches: mismatches.rows });
}));

// ---------- 3.3b Zones: h_ZoneList, Create_Zone, Update_Zone_Fee ----------

router.get('/zones', safe(async (req, res) => {
  res.json({ ok: true, rows: (await callDb('h_ZoneList')).rows }); // zone_id, zone_name, delivery_fee
}));

router.post('/zones', requireSuperAdmin, safe(async (req, res) => {
  const zone_name = String((req.body || {}).zone_name || '').trim();
  const { delivery_fee } = req.body || {};
  if (!zone_name) return bad(res, 'Enter the name of the zone.');
  if (zone_name.length > 50) return bad(res, 'The zone name can be at most 50 characters.');
  if (!isNumber(delivery_fee) || Number(delivery_fee) < 0) return bad(res, 'The delivery fee must be a number, 0 or more.');

  const r = await callDb('Create_Zone', { zone_name, delivery_fee, super_admin_id: req.admin.id });
  reply(res, 'createZone', r.returnValue, { zone_name, delivery_fee });
}));

router.patch('/zones/:zoneId/fee', requireSuperAdmin, safe(async (req, res) => {
  const zone_id = req.params.zoneId;
  const { delivery_fee } = req.body || {};
  if (!isNumber(delivery_fee) || Number(delivery_fee) < 0) return bad(res, 'The delivery fee must be a number, 0 or more.');

  const zone = (await callDb('h_ZoneList')).rows.find((z) => String(z.zone_id) === String(zone_id));
  const r = await callDb('Update_Zone_Fee', { zone_id, new_fee: delivery_fee, super_admin_id: req.admin.id });
  reply(res, 'updateZoneFee', r.returnValue, { zone_name: zone && zone.zone_name, delivery_fee });
}));

// ---------- 3.3c Zone comparison: BusinessesPerZone, ZoneDeliveryPerformance, ZoneOrderReport ----------

router.get('/reports/zones', safe(async (req, res) => {
  const range = dateRange(req, res);
  if (!range) return;

  const [zones, businesses, delivery] = await Promise.all([
    callDb('h_ZoneList'),
    callDb('BusinessesPerZone'),        // zone_id, zone_name, business_count
    callDb('ZoneDeliveryPerformance'),  // zone_id, zone_name, delivery_count, avg_tracking_time
  ]);
  // ZoneOrderReport takes one zone at a time: zone_id, zone_name, number_of_orders, avg_order_total, platform_commission
  const orders = await Promise.all(
    zones.rows.map((z) => callDb('ZoneOrderReport', { zone_id: z.zone_id, from_date: range.from, to_date: range.to }))
  );

  const byId = (rows) => new Map(rows.map((r) => [r.zone_id, r]));
  const b = byId(businesses.rows);
  const d = byId(delivery.rows);
  const o = byId(orders.flatMap((r) => r.rows));

  const rows = zones.rows.map((z) => ({
    zone_id: z.zone_id,
    zone_name: z.zone_name,
    active_businesses: b.get(z.zone_id)?.business_count ?? 0,
    orders: o.get(z.zone_id)?.number_of_orders ?? 0,
    avg_order_total: o.get(z.zone_id)?.avg_order_total ?? null,
    platform_commission: o.get(z.zone_id)?.platform_commission ?? 0,
    deliveries: d.get(z.zone_id)?.delivery_count ?? 0,
    avg_delivery_minutes: d.get(z.zone_id)?.avg_tracking_time ?? null,
  }));
  res.json({ ok: true, rows });
}));

// ---------- 3.3d Revenue of a day: Daily_Revenue_Report ----------

router.get('/reports/revenue', safe(async (req, res) => {
  const { date } = req.query;
  if (!isDate(date)) return bad(res, 'Choose a day.');
  // zone_name, business_type, number_of_suborders, gross_sales, delivery_fees, platform_commission
  const { rows } = await callDb('Daily_Revenue_Report', { report_date: date });
  const sum = (k) => rows.reduce((s, r) => s + Number(r[k] || 0), 0);
  res.json({
    ok: true,
    rows,
    totals: {
      number_of_suborders: sum('number_of_suborders'),
      gross_sales: sum('gross_sales'),
      delivery_fees: sum('delivery_fees'),
      platform_commission: sum('platform_commission'),
    },
  });
}));

// ---------- 3.3e Riders: TopRiders, RiderPerformanceSummary ----------

router.get('/reports/riders', safe(async (req, res) => {
  const range = dateRange(req, res);
  if (!range) return;
  const [top, summary] = await Promise.all([
    callDb('TopRiders', { from_date: range.from, to_date: range.to }), // rider_rank, rider_id, rider_name, completed_delivery_count
    callDb('RiderPerformanceSummary'), // rider_id, rider_name, zone_name, completed_deliveries, avg_rating
  ]);
  res.json({ ok: true, top: top.rows, summary: summary.rows });
}));

// ---------- 3.3f Market: TopSellingProducts, BusinessRatingsSummary ----------

router.get('/reports/market', safe(async (req, res) => {
  const [products, ratings] = await Promise.all([
    callDb('TopSellingProducts'),     // product_id, product_name, business_name, business_type, units_sold, total_revenue
    callDb('BusinessRatingsSummary'), // business_id, business_name, avg_rating, ratings_count
  ]);
  res.json({ ok: true, products: products.rows, ratings: ratings.rows });
}));

module.exports = router;
