// Express server for the Milestone 3 website.
//   npm install   then   npm run dev
// The React app (frontend/) talks to it through the Vite proxy on /api.

require('dotenv').config();
const path = require('path');
const fs = require('fs');
const express = require('express');
const session = require('express-session');
const { getPool } = require('./db');

const app = express();
const PORT = Number(process.env.PORT || 5050);

app.use(express.json());
app.use(
  session({
    secret: process.env.SESSION_SECRET || 'dev-secret-change-me',
    resave: false,
    saveUninitialized: false,
    cookie: { httpOnly: true, sameSite: 'lax', maxAge: 8 * 60 * 60 * 1000 },
  })
);

// ---- API ----
app.use('/api/auth', require('./routes/auth'));
app.use('/api/admin', require('./routes/student2.admin'));
// Other students mount their routers here, e.g.:
// app.use('/api/admin', require('./routes/student1.admin'));
// app.use('/api/partner', require('./routes/partner'));
// app.use('/api/rider', require('./routes/rider'));
// app.use('/api/customer', require('./routes/customer'));

app.get('/api/health', async (req, res) => {
  try {
    await getPool();
    res.json({ ok: true, database: 'connected' });
  } catch (err) {
    res.status(500).json({ ok: false, database: 'not connected', reason: err.message });
  }
});

app.use('/api', (req, res) => res.status(404).json({ ok: false, message: 'This page does not exist.' }));

// ---- Built React app (after `npm run build` in frontend/) ----
const dist = path.join(__dirname, '..', 'frontend', 'dist');
if (fs.existsSync(dist)) {
  app.use(express.static(dist));
  app.get('*', (req, res) => res.sendFile(path.join(dist, 'index.html')));
}

app.listen(PORT, () => {
  console.log(`API running on http://localhost:${PORT}`);
  getPool()
    .then(() => console.log('Connected to SQL Server'))
    .catch((err) => console.error('Could not connect to SQL Server:', err.message));
});
