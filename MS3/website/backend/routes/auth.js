// Login / logout / who am I (3.1c, 3.1d, 3.2a, 3.4a, 3.4e, 3.5a).
// Every user type logs in the same way:
//   1. <Type>LoginValidation(@username, @password) returns 1 or 0
//   2. h_GetUserId(@username) gives the user_id
//   3. the type's profile helper gives the name shown in the menu
// The session then remembers the user, so nobody ever types their own ID (3.1d).
// Registration (Customer_Register, Partner_Register, Rider_Register) is still to do.

const express = require('express');
const { callDb } = require('../dbCall');

const router = express.Router();
router.use(express.json());

const TYPES = {
  admin: { login: 'AdminLoginValidation', profile: 'h_AdminProfile', idParam: 'admin_id', nameCol: 'admin_name' },
  customer: { login: 'CustomerLoginValidation', profile: 'h_CustomerProfile', idParam: 'customer_id', nameCol: 'customer_name' },
  rider: { login: 'RiderLoginValidation', profile: 'h_RiderProfile', idParam: 'rider_id', nameCol: 'rider_name' },
  partner: { login: 'PartnerLoginValidation', profile: null },
};

// POST /api/auth/:type/login  { username, password }
router.post('/:type/login', async (req, res) => {
  const type = req.params.type;
  const t = TYPES[type];
  if (!t) return res.status(404).json({ ok: false, message: 'Unknown account type.' });

  const username = String((req.body || {}).username || '').trim();
  const password = String((req.body || {}).password || '');
  if (!username || !password) {
    return res.status(400).json({ ok: false, message: 'Enter your username and password.' });
  }

  try {
    const login = await callDb(t.login, { username, password });
    if (!Number(login.value)) {
      // The function returns 0 for a wrong password AND for a blacklisted or inactive account.
      return res.status(401).json({
        ok: false,
        message: 'Wrong username or password. If they are right, your account may be blocked: contact support.',
      });
    }

    const id = (await callDb('h_GetUserId', { username })).value;
    const profile = t.profile ? (await callDb(t.profile, { [t.idParam]: id })).rows[0] || {} : {};

    req.session.user = {
      id,
      type,
      username,
      name: profile[t.nameCol] || username,
      // admin only
      role: type === 'admin' ? profile.role : undefined,
      zone: profile.zone_name || profile.active_zone || null,
      zone_id: profile.zone_id ?? profile.active_zone_id ?? null,
    };
    res.json({ ok: true, user: req.session.user });
  } catch (err) {
    console.error(`[auth] ${type} login:`, err.message);
    res.status(500).json({ ok: false, message: 'We could not log you in right now. Try again in a moment.' });
  }
});

// POST /api/auth/logout
router.post('/logout', (req, res) => {
  req.session.destroy(() => {
    res.clearCookie('connect.sid');
    res.json({ ok: true, message: 'You are logged out.' });
  });
});

// GET /api/auth/me
router.get('/me', (req, res) => {
  if (!req.session.user) return res.status(401).json({ ok: false, message: 'Not logged in.' });
  res.json({ ok: true, user: req.session.user });
});

module.exports = router;
