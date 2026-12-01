// Pages of a user type open only for a signed-in user of that type (3.1c).
// routes/auth.js stores the signed-in user as:
//   req.session.user = { id, type: 'admin' | 'customer' | 'partner' | 'rider', name, role, zone, zone_id }

// For any user type (teammates):  router.use(requireUser('customer'))  ->  req.user.id
function requireUser(type) {
  return (req, res, next) => {
    const u = req.session && req.session.user;
    if (!u || u.type !== type) return res.status(401).json({ ok: false, message: `Please log in as a ${type}.` });
    req.user = u;
    next();
  };
}

const isSuper = (admin) => !!admin && admin.role === 'Super Admin';

function requireAdmin(req, res, next) {
  const u = req.session && req.session.user;
  if (!u || u.type !== 'admin') return res.status(401).json({ ok: false, message: 'Please log in as an admin.' });
  req.admin = { id: u.id, role: u.role, name: u.name, zone: u.zone, zone_id: u.zone_id };
  next();
}

function requireSuperAdmin(req, res, next) {
  if (!isSuper(req.admin)) return res.status(403).json({ ok: false, message: 'Only a Super Admin can do this.' });
  next();
}

module.exports = { requireUser, requireAdmin, requireSuperAdmin, isSuper };
