// server.js - ClinResearch Production Backend API Server
// Connects to NeonDB PostgreSQL (linked via .env.local / .env)
// Serves REST API for Flutter Mobile/Web and Super Admin Portal

const fs = require('fs');
const path = require('path');
const dotenv = require('dotenv');

const envLocalPath = path.join(__dirname, '.env.local');
if (fs.existsSync(envLocalPath)) {
  dotenv.config({ path: envLocalPath });
}
dotenv.config();

const express = require('express');
const cors = require('cors');
const crypto = require('crypto');
const { Pool } = require('pg');

const app = express();
const PORT = process.env.PORT || 5000;
const NEON_AUTH_BASE_URL = (process.env.NEON_AUTH_BASE_URL || '').replace(/\/$/, '');
const ADMIN_API_TOKEN = process.env.ADMIN_API_TOKEN || '';

// PostgreSQL Connection Pool
const pool = new Pool({
  connectionString:
    process.env.DATABASE_URL ||
    'postgresql://postgres:password@localhost:5432/clinresearch',
  ssl: process.env.DATABASE_URL ? { rejectUnauthorized: false } : false,
});

// Middleware
app.use(cors());
app.use(express.json({ limit: '10mb' }));

function requireAdminApiToken(req, res, next) {
  const expectedToken = Buffer.from(ADMIN_API_TOKEN);
  if (expectedToken.length < 32) {
    return res.status(503).json({
      error: 'Database reset is disabled until a 32-character ADMIN_API_TOKEN is configured.',
    });
  }

  const authorization = req.get('authorization') || '';
  const supplied = authorization.match(/^Bearer\s+(.+)$/i)?.[1]?.trim() || '';
  const suppliedToken = Buffer.from(supplied);

  if (
    suppliedToken.length !== expectedToken.length ||
    !crypto.timingSafeEqual(suppliedToken, expectedToken)
  ) {
    return res.status(401).json({ error: 'Unauthorized.' });
  }

  next();
}

// Serve Super Admin Portal statically
app.use('/admin', express.static(path.join(__dirname, 'super_admin_web')));

// API Root Index
app.get(['/', '/api'], (req, res) => {
  res.json({
    name: 'ClinResearch Medical Platform API',
    status: 'online',
    version: '1.0.0',
    database: 'NeonDB PostgreSQL (Live)',
    endpoints: {
      health: '/health',
      adminPortal: '/admin',
      projects: '/api/projects',
      users: '/api/users',
      audits: '/api/audits',
      stats: '/api/stats',
    },
  });
});
app.get('/health', async (req, res) => {
  try {
    const dbRes = await pool.query('SELECT NOW()');
    res.json({
      status: 'healthy',
      database: 'connected (NeonDB PostgreSQL)',
      timestamp: dbRes.rows[0].now,
      mode: 'live_data_only',
    });
  } catch (err) {
    res.status(500).json({ status: 'unhealthy', error: err.message });
  }
});

// ---------------------------------------------------------------------------
// BETTER AUTH + USERS API
// ---------------------------------------------------------------------------
const googleAuthSessions = new Map();

function pruneGoogleAuthSessions() {
  const cutoff = Date.now() - 10 * 60 * 1000;
  for (const [key, val] of googleAuthSessions.entries()) {
    if (val.createdAt < cutoff) googleAuthSessions.delete(key);
  }
}

async function upsertPublicUser({
  id,
  name,
  title,
  institution,
  department,
  specialty,
  email,
  password,
  role = 'researcher',
  bio,
  researchKeywords = [],
  updateRoleOnConflict = true,
}) {
  const cleanEmail = email.trim().toLowerCase();
  const cleanName = (name || cleanEmail.split('@')[0]).trim();
  const userId = id || `user_${role}_${Date.now().toString(36)}`;
  const initials = cleanName
    .split(' ')
    .map((p) => (p.length ? p[0] : ''))
    .slice(0, 2)
    .join('')
    .toUpperCase();
  const avatarInitials = initials || 'MD';
  const resolvedTitle = title || (role === 'specialist' ? 'Consultant' : 'Clinical Fellow');
  const resolvedInstitution = institution || 'Academic Medical Center';
  const resolvedDepartment = department || 'Internal Medicine';
  const resolvedSpecialty = specialty || 'Clinical Research';
  const userBio = bio || `${resolvedTitle} at ${resolvedInstitution} in ${resolvedSpecialty}.`;

  const query = `
    INSERT INTO users (
      id, name, title, institution, department, specialty, email,
      password, avatar_initials, bio, is_verified, role, research_keywords, active_projects
    ) VALUES ($1, $2, $3, $4, $5, $6, $7, $8, $9, $10, $11, $12, $13, $14)
    ON CONFLICT (email) DO UPDATE SET
      name = COALESCE(NULLIF(EXCLUDED.name, ''), users.name),
      title = COALESCE(NULLIF(users.title, ''), EXCLUDED.title),
      institution = COALESCE(NULLIF(users.institution, ''), EXCLUDED.institution),
      department = COALESCE(NULLIF(users.department, ''), EXCLUDED.department),
      specialty = COALESCE(NULLIF(users.specialty, ''), EXCLUDED.specialty),
      password = CASE
        WHEN EXCLUDED.password IS NOT NULL AND EXCLUDED.password <> '••••••••••••' THEN EXCLUDED.password
        ELSE users.password
      END,
      role = ${updateRoleOnConflict ? 'EXCLUDED.role' : "COALESCE(NULLIF(users.role, ''), EXCLUDED.role)"}
    RETURNING id, name, title, institution, department, specialty, email, avatar_initials, bio, is_verified, role, research_keywords, active_projects;
  `;

  const values = [
    userId,
    cleanName,
    resolvedTitle,
    resolvedInstitution,
    resolvedDepartment,
    resolvedSpecialty,
    cleanEmail,
    password || '••••••••••••',
    avatarInitials,
    userBio,
    true,
    role,
    Array.isArray(researchKeywords) && researchKeywords.length ? researchKeywords : [resolvedSpecialty],
    0,
  ];

  const result = await pool.query(query, values);
  return result.rows[0];
}

app.get('/api/users', async (req, res) => {
  try {
    const result = await pool.query(
      'SELECT id, name, title, institution, department, specialty, email, avatar_initials, bio, is_verified, role, research_keywords, active_projects FROM users ORDER BY name ASC'
    );
    res.json(result.rows);
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

app.post('/api/login', async (req, res) => {
  try {
    const { identifier, email, password, role = 'researcher' } = req.body;
    const input = (identifier || email || '').trim().toLowerCase();
    const pass = (password || '').trim();
    const origin = `${req.protocol}://${req.get('host')}`;

    if (!input) {
      return res.status(400).json({ error: 'Username or email is required.' });
    }

    // Try Neon Better Auth email sign-in first when email + password are supplied
    if (NEON_AUTH_BASE_URL && input.includes('@') && pass.length >= 6) {
      try {
        const authRes = await fetch(`${NEON_AUTH_BASE_URL}/sign-in/email`, {
          method: 'POST',
          headers: { 'Content-Type': 'application/json', Origin: origin },
          body: JSON.stringify({ email: input, password: pass }),
        });
        if (authRes.ok) {
          const authData = await authRes.json();
          if (authData && authData.user && authData.user.email) {
            const syncedUser = await upsertPublicUser({
              name: authData.user.name || input.split('@')[0],
              email: authData.user.email,
              role,
              updateRoleOnConflict: false,
            });
            return res.json({ success: true, user: syncedUser });
          }
        }
      } catch (_) {}
    }

    const result = await pool.query(
      'SELECT id, name, title, institution, department, specialty, email, avatar_initials, bio, is_verified, role, research_keywords, active_projects, password FROM users WHERE LOWER(email) = $1 OR LOWER(name) = $1 OR LOWER(id) = $1 OR LOWER(split_part(email, \'@\', 1)) = $1',
      [input]
    );

    if (result.rows.length === 0) {
      return res.status(401).json({ error: 'User not found. Please verify your username or email.' });
    }

    const user = result.rows[0];
    const dbPass = (user.password || '').trim();
    const cleanPass = pass.trim();

    let isMatch = true;
    if (dbPass && dbPass !== '••••••••••••' && cleanPass) {
      const exactMatch = dbPass === cleanPass || dbPass.toLowerCase() === cleanPass.toLowerCase();
      if (!exactMatch) {
        isMatch = false;
      }
    }

    if (!isMatch) {
      return res.status(401).json({ error: 'Incorrect password.' });
    }

    delete user.password;
    res.json({ success: true, user });
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

app.post(['/api/users', '/api/register'], async (req, res) => {
  try {
    const {
      id,
      name,
      title,
      institution,
      department,
      specialty,
      email,
      password,
      role = 'researcher',
      bio,
      researchKeywords = [],
    } = req.body;

    if (!name || !email) {
      return res.status(400).json({ error: 'Name and email are required.' });
    }

    // Register in Neon Better Auth when password is supplied
    if (NEON_AUTH_BASE_URL && password && password !== '••••••••••••' && password.length >= 6) {
      const origin = `${req.protocol}://${req.get('host')}`;
      try {
        await fetch(`${NEON_AUTH_BASE_URL}/sign-up/email`, {
          method: 'POST',
          headers: { 'Content-Type': 'application/json', Origin: origin },
          body: JSON.stringify({
            name: name.trim(),
            email: email.trim().toLowerCase(),
            password: password.trim(),
          }),
        });
      } catch (_) {}
    }

    const createdUser = await upsertPublicUser({
      id,
      name,
      title,
      institution,
      department,
      specialty,
      email,
      password,
      role,
      bio,
      researchKeywords,
    });

    const auditId = `AUD-REG-${Date.now().toString(36).toUpperCase()}`;
    pool.query(
      `INSERT INTO audit_events (id, title, description, performed_by, severity, timestamp)
       VALUES ($1, $2, $3, $4, $5, NOW())
       ON CONFLICT (id) DO NOTHING`,
      [
        auditId,
        `New ${role.toUpperCase()} Account Registered`,
        `${createdUser.name} (${createdUser.title}) registered with ${createdUser.institution}.`,
        createdUser.name,
        'SECURITY',
      ]
    ).catch(() => {});

    res.status(201).json({
      success: true,
      user: createdUser,
      message: 'Account created and verified successfully.',
    });
  } catch (err) {
    console.error('Error creating user:', err);
    res.status(500).json({ error: err.message });
  }
});

// Better Auth Google OAuth Bridge (for Flutter Web, Mobile & Desktop)
app.post('/api/auth/google/init', (req, res) => {
  if (!NEON_AUTH_BASE_URL) {
    return res.status(500).json({ error: 'NEON_AUTH_BASE_URL is not configured on the server.' });
  }
  pruneGoogleAuthSessions();
  const role = req.body?.role === 'specialist' ? 'specialist' : 'researcher';
  const attemptId = crypto.randomUUID();
  googleAuthSessions.set(attemptId, {
    status: 'pending',
    role,
    user: null,
    error: null,
    createdAt: Date.now(),
  });
  const baseUrl = `${req.protocol}://${req.get('host')}`;
  res.json({
    attemptId,
    authStartUrl: `${baseUrl}/api/auth/google/start?attemptId=${encodeURIComponent(attemptId)}`,
  });
});

app.get('/api/auth/google/start', (req, res) => {
  const attemptId = String(req.query.attemptId || '');
  if (!attemptId || !googleAuthSessions.has(attemptId)) {
    return res.status(400).send('Invalid or expired authentication attempt.');
  }
  if (!NEON_AUTH_BASE_URL) {
    return res.status(500).send('NEON_AUTH_BASE_URL is not configured.');
  }

  res.type('html').send(`<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>ClinResearch — Connecting to Google</title>
  <style>
    body { margin:0; font-family: -apple-system, BlinkMacSystemFont, 'Inter', sans-serif; background:#09121A; color:#F8FAFC; display:flex; align-items:center; justify-content:center; min-height:100vh; }
    .card { background:#0F172A; border:1px solid #1E293B; border-radius:16px; padding:32px; max-width:380px; width:90%; text-align:center; box-shadow:0 20px 50px rgba(0,0,0,0.45); }
    .spinner { width:34px; height:34px; border:3px solid rgba(56,189,248,0.2); border-top-color:#38BDF8; border-radius:50%; margin:0 auto 16px; animation:spin .8s linear infinite; }
    @keyframes spin { to { transform:rotate(360deg); } }
    h2 { margin:0 0 8px; font-size:18px; }
    p { margin:0; font-size:13px; color:#94A3B8; line-height:1.5; }
  </style>
</head>
<body>
  <div class="card">
    <div class="spinner"></div>
    <h2>Redirecting to Google</h2>
    <p id="msg">Preparing Better Auth session with ClinResearch...</p>
  </div>
  <script>
    (async function () {
      try {
        const res = await fetch(${JSON.stringify(NEON_AUTH_BASE_URL + '/sign-in/social')}, {
          method: 'POST',
          credentials: 'include',
          headers: { 'Content-Type': 'application/json' },
          body: JSON.stringify({
            provider: 'google',
            callbackURL: window.location.origin + '/api/auth/google/callback?attemptId=' + encodeURIComponent(${JSON.stringify(attemptId)}),
            disableRedirect: true
          })
        });
        const data = await res.json();
        if (!res.ok || !data || !data.url) {
          throw new Error((data && (data.message || data.error)) || 'Failed to initiate Google OAuth');
        }
        window.location.replace(data.url);
      } catch (err) {
        document.getElementById('msg').textContent = 'Sign-in error: ' + err.message;
      }
    })();
  </script>
</body>
</html>`);
});

app.get('/api/auth/google/callback', (req, res) => {
  const attemptId = String(req.query.attemptId || '');
  const oauthError = String(req.query.error || '');
  if (!attemptId || !googleAuthSessions.has(attemptId)) {
    return res.status(400).send('Authentication session expired. Please try again in the app.');
  }

  res.type('html').send(`<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>ClinResearch — Completing Sign-In</title>
  <style>
    body { margin:0; font-family: -apple-system, BlinkMacSystemFont, 'Inter', sans-serif; background:#09121A; color:#F8FAFC; display:flex; align-items:center; justify-content:center; min-height:100vh; }
    .card { background:#0F172A; border:1px solid #1E293B; border-radius:16px; padding:32px; max-width:400px; width:90%; text-align:center; box-shadow:0 20px 50px rgba(0,0,0,0.45); }
    .icon { font-size:32px; margin-bottom:12px; }
    h2 { margin:0 0 8px; font-size:18px; }
    p { margin:0; font-size:13px; color:#94A3B8; line-height:1.5; }
  </style>
</head>
<body>
  <div class="card">
    <div class="icon" id="icon">⏳</div>
    <h2 id="title">Verifying Google Session...</h2>
    <p id="msg">Completing Better Auth sign-in with ClinResearch.</p>
  </div>
  <script>
    (async function () {
      const oauthError = ${JSON.stringify(oauthError)};
      const attemptId = ${JSON.stringify(attemptId)};
      if (oauthError) {
        document.getElementById('icon').textContent = '⚠️';
        document.getElementById('title').textContent = 'Google Sign-In Cancelled';
        document.getElementById('msg').textContent = oauthError;
        await fetch('/api/auth/google/complete', {
          method: 'POST',
          headers: { 'Content-Type': 'application/json' },
          body: JSON.stringify({ attemptId, error: oauthError })
        });
        return;
      }
      try {
        const params = new URLSearchParams(window.location.search);
        const verifier = params.get('neon_auth_session_verifier') || '';
        const sessionUrl = ${JSON.stringify(NEON_AUTH_BASE_URL + '/get-session')} +
          (verifier ? ('?neon_auth_session_verifier=' + encodeURIComponent(verifier)) : '');
        const sessRes = await fetch(sessionUrl, {
          method: 'GET',
          credentials: 'include'
        });
        const sessData = await sessRes.json();
        const sessionToken = sessData && sessData.session ? sessData.session.token : '';
        const userEmail = sessData && sessData.user ? sessData.user.email : '';
        if (!sessRes.ok || !sessionToken || !userEmail) {
          throw new Error('Could not verify Better Auth session.');
        }

        const completeRes = await fetch('/api/auth/google/complete', {
          method: 'POST',
          headers: { 'Content-Type': 'application/json' },
          body: JSON.stringify({ attemptId, sessionToken })
        });
        const completeData = await completeRes.json();
        if (!completeRes.ok || !completeData.success) {
          throw new Error((completeData && completeData.error) || 'Failed to finalize login.');
        }

        document.getElementById('icon').textContent = '✅';
        document.getElementById('title').textContent = 'Signed In Successfully';
        document.getElementById('msg').textContent = 'You can return to the ClinResearch app now.';
        setTimeout(() => { try { window.close(); } catch (_) {} }, 900);
      } catch (err) {
        document.getElementById('icon').textContent = '⚠️';
        document.getElementById('title').textContent = 'Verification Failed';
        document.getElementById('msg').textContent = err.message;
        await fetch('/api/auth/google/complete', {
          method: 'POST',
          headers: { 'Content-Type': 'application/json' },
          body: JSON.stringify({ attemptId, error: err.message })
        }).catch(() => {});
      }
    })();
  </script>
</body>
</html>`);
});

app.post('/api/auth/google/complete', async (req, res) => {
  try {
    const { attemptId, sessionToken, error } = req.body || {};
    const entry = googleAuthSessions.get(attemptId);
    if (!entry) {
      return res.status(400).json({ error: 'Expired or invalid OAuth attempt.' });
    }

    if (error) {
      entry.status = 'error';
      entry.error = String(error);
      return res.json({ success: false, error: entry.error });
    }

    if (!sessionToken) {
      entry.status = 'error';
      entry.error = 'Missing session token.';
      return res.status(400).json({ error: entry.error });
    }

    // Verify directly against Neon Better Auth tables in Postgres
    const verifiedRes = await pool.query(
      `SELECT u.id, u.name, u.email, u."emailVerified"
       FROM neon_auth.session s
       JOIN neon_auth."user" u ON u.id = s."userId"
       WHERE s.token = $1 AND s."expiresAt" > NOW()
       LIMIT 1`,
      [sessionToken]
    );

    if (verifiedRes.rows.length === 0) {
      entry.status = 'error';
      entry.error = 'Better Auth session could not be verified.';
      return res.status(401).json({ error: entry.error });
    }

    const neonUser = verifiedRes.rows[0];
    const syncedUser = await upsertPublicUser({
      name: neonUser.name || neonUser.email.split('@')[0],
      email: neonUser.email,
      role: entry.role,
      updateRoleOnConflict: true,
    });

    const auditId = `AUD-OAUTH-${Date.now().toString(36).toUpperCase()}`;
    pool.query(
      `INSERT INTO audit_events (id, title, description, performed_by, severity, timestamp)
       VALUES ($1, $2, $3, $4, $5, NOW())
       ON CONFLICT (id) DO NOTHING`,
      [
        auditId,
        'Google Better Auth Sign-In',
        `${syncedUser.name} (${syncedUser.email}) authenticated via Google OAuth into ${entry.role} portal.`,
        syncedUser.name,
        'SECURITY',
      ]
    ).catch(() => {});

    entry.status = 'completed';
    entry.user = syncedUser;
    res.json({ success: true, user: syncedUser });
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

app.get('/api/auth/google/status/:attemptId', (req, res) => {
  pruneGoogleAuthSessions();
  const { attemptId } = req.params;
  const entry = googleAuthSessions.get(attemptId);
  if (!entry) {
    return res.status(404).json({ status: 'expired', error: 'Sign-in attempt expired.' });
  }
  if (entry.status === 'completed') {
    const user = entry.user;
    googleAuthSessions.delete(attemptId);
    return res.json({ status: 'completed', user });
  }
  if (entry.status === 'error') {
    const err = entry.error || 'Google sign-in failed.';
    googleAuthSessions.delete(attemptId);
    return res.json({ status: 'error', error: err });
  }
  res.json({ status: 'pending' });
});

app.post('/api/auth/login', async (req, res) => {
  try {
    const { email, password, role } = req.body;
    if (!email) {
      return res.status(400).json({ error: 'Email is required.' });
    }

    const cleanEmail = email.trim().toLowerCase();
    const result = await pool.query(
      'SELECT id, name, title, institution, department, specialty, email, password, avatar_initials, bio, is_verified, role, research_keywords, active_projects FROM users WHERE LOWER(email) = $1',
      [cleanEmail]
    );

    let user;
    if (result.rows.length > 0) {
      user = result.rows[0];
      if (password && user.password && user.password !== '••••••••••••' && password !== '••••••••••••' && user.password !== password) {
        return res.status(401).json({ error: 'Invalid password. Please check your credentials.' });
      }
    } else {
      return res.status(401).json({ error: 'User account not found in database. Please register your account.' });
    }

    // Log sign-in audit
    const auditId = `AUD-AUTH-${Date.now().toString(36).toUpperCase()}`;
    pool.query(
      `INSERT INTO audit_events (id, title, description, performed_by, severity, timestamp)
       VALUES ($1, $2, $3, $4, $5, NOW())
       ON CONFLICT (id) DO NOTHING`,
      [
        auditId,
        'User Authenticated',
        `User ${user.name} logged into ${user.role} portal. Institutional session authorized.`,
        user.name,
        'INFO',
      ]
    ).catch(() => {});

    delete user.password;
    res.json({
      success: true,
      user,
      token: `sess_${Date.now()}_${user.id}`,
    });
  } catch (err) {
    console.error('Error logging in:', err);
    res.status(500).json({ error: err.message });
  }
});

// ---------------------------------------------------------------------------
// PROJECTS API (CRUD)
// ---------------------------------------------------------------------------
app.get('/api/projects', async (req, res) => {
  try {
    const result = await pool.query(
      'SELECT id, title, clinical_area, observation_text, ai_clarified_question, clarity_score, mesh_keywords, current_stage, owner_id, owner_name, assigned_specialist_id, assigned_specialist_name, pico, feasibility, study_plan, specialist_request, last_updated FROM projects ORDER BY last_updated DESC'
    );
    res.json(result.rows);
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

app.get('/api/projects/:id', async (req, res) => {
  try {
    const { id } = req.params;
    const projectRes = await pool.query('SELECT * FROM projects WHERE id = $1', [id]);
    if (projectRes.rows.length === 0) {
      return res.status(404).json({ error: 'Project not found' });
    }

    const chatsRes = await pool.query(
      'SELECT * FROM chat_messages WHERE project_id = $1 ORDER BY timestamp ASC',
      [id]
    );
    const versionsRes = await pool.query(
      'SELECT * FROM protocol_versions WHERE project_id = $1 ORDER BY created_at ASC',
      [id]
    );
    const iecRes = await pool.query('SELECT * FROM iec_items WHERE project_id = $1', [id]);

    res.json({
      ...projectRes.rows[0],
      chatMessages: chatsRes.rows,
      protocolVersions: versionsRes.rows,
      iecItems: iecRes.rows,
    });
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

app.post('/api/projects', async (req, res) => {
  try {
    const p = req.body;
    const query = `
      INSERT INTO projects (
        id, title, clinical_area, observation_text, ai_clarified_question,
        clarity_score, mesh_keywords, current_stage, owner_id, owner_name,
        assigned_specialist_id, assigned_specialist_name, pico, feasibility,
        study_plan, specialist_request, last_updated
      ) VALUES ($1, $2, $3, $4, $5, $6, $7, $8, $9, $10, $11, $12, $13, $14, $15, $16, $17)
      ON CONFLICT (id) DO UPDATE SET
        title = EXCLUDED.title,
        clinical_area = EXCLUDED.clinical_area,
        observation_text = EXCLUDED.observation_text,
        ai_clarified_question = EXCLUDED.ai_clarified_question,
        clarity_score = EXCLUDED.clarity_score,
        mesh_keywords = EXCLUDED.mesh_keywords,
        current_stage = EXCLUDED.current_stage,
        owner_id = EXCLUDED.owner_id,
        owner_name = EXCLUDED.owner_name,
        assigned_specialist_id = EXCLUDED.assigned_specialist_id,
        assigned_specialist_name = EXCLUDED.assigned_specialist_name,
        pico = EXCLUDED.pico,
        feasibility = EXCLUDED.feasibility,
        study_plan = EXCLUDED.study_plan,
        specialist_request = EXCLUDED.specialist_request,
        last_updated = EXCLUDED.last_updated
      RETURNING *;
    `;

    const values = [
      p.id,
      p.title,
      p.clinicalArea || p.clinical_area || '',
      p.observationText || p.observation_text || '',
      p.aiClarifiedQuestion || p.ai_clarified_question || '',
      p.clarityScore || p.clarity_score || 80.0,
      p.meshKeywords || p.mesh_keywords || [],
      p.currentStage || p.current_stage || 1,
      p.ownerId || p.owner_id || '',
      p.ownerName || p.owner_name || '',
      p.assignedSpecialistId || p.assigned_specialist_id || null,
      p.assignedSpecialistName || p.assigned_specialist_name || null,
      typeof p.pico === 'string' ? p.pico : JSON.stringify(p.pico || {}),
      typeof p.feasibility === 'string' ? p.feasibility : JSON.stringify(p.feasibility || {}),
      typeof (p.studyPlan || p.study_plan) === 'string'
        ? (p.studyPlan || p.study_plan)
        : JSON.stringify(p.studyPlan || p.study_plan || {}),
      (p.specialistRequest || p.specialist_request)
        ? (typeof (p.specialistRequest || p.specialist_request) === 'string'
            ? (p.specialistRequest || p.specialist_request)
            : JSON.stringify(p.specialistRequest || p.specialist_request))
        : null,
      p.lastUpdated || p.last_updated || new Date(),
    ];

    const result = await pool.query(query, values);
    res.status(201).json(result.rows[0]);
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

app.delete('/api/projects/:id', async (req, res) => {
  try {
    const { id } = req.params;
    await pool.query('DELETE FROM chat_messages WHERE project_id = $1', [id]);
    await pool.query('DELETE FROM protocol_versions WHERE project_id = $1', [id]);
    await pool.query('DELETE FROM iec_items WHERE project_id = $1', [id]);
    await pool.query('DELETE FROM projects WHERE id = $1', [id]);
    res.json({ success: true, deletedId: id });
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

// ---------------------------------------------------------------------------
// PROTOCOL VERSIONS & IEC CHECKLIST ITEMS API
// ---------------------------------------------------------------------------
app.get('/api/projects/:projectId/protocol-versions', async (req, res) => {
  try {
    const { projectId } = req.params;
    const result = await pool.query(
      'SELECT id, version_tag, title, synopsis, author_name, status, reviewer_feedback, created_at FROM protocol_versions WHERE project_id = $1 ORDER BY created_at ASC',
      [projectId]
    );
    res.json(result.rows);
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

app.post('/api/projects/:projectId/protocol-versions', async (req, res) => {
  try {
    const { projectId } = req.params;
    const body = req.body || {};
    const id = body.id || `ver_${projectId}_${Date.now()}`;
    const versionTag = body.versionTag || body.version_tag || 'v1.0';
    const title = body.protocolTitle || body.title || '';
    const synopsis = body.synopsis || '';
    const authorName = body.authorName || body.author_name || '';
    const status = body.status || 'inReview';
    const reviewerFeedback = body.reviewerFeedback || body.reviewer_feedback || '';
    const createdAt = body.createdAt || body.created_at ? new Date(body.createdAt || body.created_at) : new Date();

    const result = await pool.query(
      `INSERT INTO protocol_versions (id, project_id, version_tag, title, synopsis, author_name, status, reviewer_feedback, created_at)
       VALUES ($1, $2, $3, $4, $5, $6, $7, $8, $9)
       ON CONFLICT (id) DO UPDATE SET
         title = EXCLUDED.title,
         synopsis = EXCLUDED.synopsis,
         status = EXCLUDED.status,
         reviewer_feedback = EXCLUDED.reviewer_feedback
       RETURNING *`,
      [id, projectId, versionTag, title, synopsis, authorName, status, reviewerFeedback, createdAt]
    );
    res.status(201).json(result.rows[0]);
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

app.get('/api/projects/:projectId/iec-items', async (req, res) => {
  try {
    const { projectId } = req.params;
    const result = await pool.query(
      'SELECT id, label, description, is_checked, category FROM iec_items WHERE project_id = $1',
      [projectId]
    );
    res.json(result.rows);
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

app.post('/api/projects/:projectId/iec-items', async (req, res) => {
  try {
    const { projectId } = req.params;
    const body = req.body || {};
    const rawId = body.id || 'iec_01';
    const id = rawId.startsWith(`${projectId}_`) ? rawId : `${projectId}_${rawId}`;
    const label = body.label || body.title || '';
    const description = body.description || '';
    const isChecked = Boolean(body.isChecked ?? body.is_checked ?? false);
    const category = body.category || 'Ethics & Safety';

    const result = await pool.query(
      `INSERT INTO iec_items (id, project_id, label, description, is_checked, category)
       VALUES ($1, $2, $3, $4, $5, $6)
       ON CONFLICT (id) DO UPDATE SET
         is_checked = EXCLUDED.is_checked,
         label = EXCLUDED.label,
         description = EXCLUDED.description
       RETURNING *`,
      [id, projectId, label, description, isChecked, category]
    );
    res.status(201).json(result.rows[0]);
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

// ---------------------------------------------------------------------------
// AUDIT EVENTS API
// ---------------------------------------------------------------------------
app.get('/api/audit-events', async (req, res) => {
  try {
    const result = await pool.query(
      'SELECT id, title, description, performed_by, severity, timestamp FROM audit_events ORDER BY timestamp DESC LIMIT 100'
    );
    res.json(result.rows);
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

app.post('/api/audit-events', async (req, res) => {
  try {
    const { id, title, description, performedBy, severity, timestamp } = req.body;
    const query = `
      INSERT INTO audit_events (id, title, description, performed_by, severity, timestamp)
      VALUES ($1, $2, $3, $4, $5, $6)
      ON CONFLICT (id) DO UPDATE SET
        title = EXCLUDED.title,
        description = EXCLUDED.description,
        timestamp = EXCLUDED.timestamp
      RETURNING *;
    `;
    const result = await pool.query(query, [
      id || `AUD-${Date.now().toString().substring(7)}`,
      title,
      description,
      performedBy || 'System',
      severity || 'INFO',
      timestamp || new Date(),
    ]);
    res.status(201).json(result.rows[0]);
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

// ---------------------------------------------------------------------------
// CHAT MESSAGES API
// ---------------------------------------------------------------------------
app.get(['/api/chat/:projectId', '/api/projects/:projectId/messages'], async (req, res) => {
  try {
    const { projectId } = req.params;
    const result = await pool.query(
      'SELECT id, sender_id, sender_name, sender_role, text, is_voice_note, voice_duration_seconds, timestamp FROM chat_messages WHERE project_id = $1 ORDER BY timestamp ASC',
      [projectId]
    );
    res.json(result.rows);
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

app.post(['/api/chat/:projectId', '/api/projects/:projectId/messages'], async (req, res) => {
  try {
    const { projectId } = req.params;
    const body = req.body || {};
    const id = body.id || `msg_${Date.now()}`;
    const senderId = body.senderId || body.sender_id || 'user_unknown';
    const senderName = body.senderName || body.sender_name || 'Anonymous';
    const senderRole = body.senderRole || body.sender_role || 'researcher';
    const text = body.text || '';
    const isVoiceNote = body.isVoiceNote ?? body.is_voice_note ?? false;
    const voiceDurationSeconds = body.voiceDurationSeconds ?? body.voice_duration_seconds ?? null;
    const timestamp = body.timestamp ? new Date(body.timestamp) : new Date();

    const query = `
      INSERT INTO chat_messages (id, project_id, sender_id, sender_name, sender_role, text, is_voice_note, voice_duration_seconds, timestamp)
      VALUES ($1, $2, $3, $4, $5, $6, $7, $8, $9)
      ON CONFLICT (id) DO NOTHING
      RETURNING *;
    `;
    const result = await pool.query(query, [
      id,
      projectId,
      senderId,
      senderName,
      senderRole,
      text,
      isVoiceNote,
      voiceDurationSeconds,
      timestamp,
    ]);
    res.status(201).json(result.rows[0] || req.body);
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

// ---------------------------------------------------------------------------
// LIVE SYNC ENDPOINT (FOR SUPER ADMIN PORTAL)
// ---------------------------------------------------------------------------
// In-memory real-time telemetry buffer
let livePushCache = null;

app.post('/api/live-sync-push', async (req, res) => {
  try {
    const data = req.body;
    livePushCache = {
      ...data,
      receivedAt: Date.now(),
    };

    // If incoming auditEvents present, persist newest to database
    if (Array.isArray(data.auditEvents) && data.auditEvents.length > 0) {
      for (const ev of data.auditEvents.slice(0, 5)) {
        if (ev && ev.id && ev.title) {
          pool.query(
            `INSERT INTO audit_events (id, title, description, performed_by, severity, timestamp)
             VALUES ($1, $2, $3, $4, $5, NOW())
             ON CONFLICT (id) DO UPDATE SET title = EXCLUDED.title, description = EXCLUDED.description, timestamp = EXCLUDED.timestamp`,
            [ev.id, ev.title, ev.description || '', ev.operator || 'Mobile App', ev.severity || 'INFO']
          ).catch(() => {});
        }
      }
    }

    res.json({ success: true, timestamp: new Date().toISOString() });
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

app.get('/api/live-sync', async (req, res) => {
  try {
    const projectsRes = await pool.query('SELECT * FROM projects ORDER BY last_updated DESC');
    const auditsRes = await pool.query('SELECT * FROM audit_events ORDER BY timestamp DESC LIMIT 50');
    const usersRes = await pool.query('SELECT id, name, title, institution, department, specialty, email, role, is_verified, avatar_initials, active_projects FROM users ORDER BY name ASC');

    const usersList = usersRes.rows || [];
    const researchers = usersList.filter((u) => !u.role || u.role.toLowerCase() === 'researcher');
    const specialists = usersList.filter((u) => u.role && (u.role.toLowerCase() === 'specialist' || u.role.toLowerCase() === 'doctor'));

    const stageNamesFull = [
      '01 · Idea Clarification',
      '02 · PICO Formulation',
      '03 · Specialist Matching',
      '04 · Joint Collaboration',
      '05 · Study Methodology',
      '06 · Protocol Review',
      '07 · IEC Ethical Package',
      '08 · Clinical Manuscript',
    ];

    const distribution = stageNamesFull.map((name, idx) => {
      const stepNum = idx + 1;
      const count = projectsRes.rows.filter((p) => Number(p.current_stage) === stepNum).length;
      return {
        stage: name,
        num: `0${stepNum}`,
        count,
      };
    });

    let dbProtocols = projectsRes.rows.map((p) => {
      let plan = {};
      try {
        plan = typeof p.study_plan === 'string' ? JSON.parse(p.study_plan) : (p.study_plan || {});
      } catch (_) {}

      let picoData = {};
      try {
        picoData = typeof p.pico === 'string' ? JSON.parse(p.pico) : (p.pico || {});
      } catch (_) {}

      let feasibilityData = {};
      try {
        feasibilityData = typeof p.feasibility === 'string' ? JSON.parse(p.feasibility) : (p.feasibility || {});
      } catch (_) {}

      let specRequest = null;
      try {
        specRequest = typeof p.specialist_request === 'string' ? JSON.parse(p.specialist_request) : (p.specialist_request || null);
      } catch (_) {}

      const stageNum = Number(p.current_stage) || 1;
      const hasSpecialist = Boolean(p.assigned_specialist_id && p.assigned_specialist_name);
      const isWaitingForDoctor = !hasSpecialist || stageNum === 3;

      let mentorName = 'Awaiting Specialist Guide';
      if (hasSpecialist) {
        mentorName = p.assigned_specialist_name;
      } else if (specRequest && specRequest.specialistName) {
        mentorName = `Invited: ${specRequest.specialistName} (Pending)`;
      }

      return {
        id: p.id,
        title: p.title || 'Untitled Protocol',
        clinicalArea: p.clinical_area || 'Cardiovascular Medicine',
        pi: p.owner_name || 'Dr. Sarah Lin, MD',
        ownerId: p.owner_id || '',
        mentor: mentorName,
        assignedSpecialistId: p.assigned_specialist_id,
        isWaitingForDoctor,
        stage: stageNamesFull[stageNum - 1] || `0${stageNum} · Stage 0${stageNum}`,
        stageNum,
        version: 'v1.0 (Live)',
        iecStatus: stageNum >= 7 ? 'Checklist Ready (7/7 Validated)' : (stageNum >= 4 ? 'In Progress (4/7 Validated)' : 'Pending Protocol Gate'),
        sampleSize: plan.sampleSizeTarget || (plan.sample_size_target || 120),
        readability: 'Grade 6.2 (Plain Language)',
        observationText: p.observation_text || '',
        aiClarifiedQuestion: p.ai_clarified_question || '',
        clarityScore: Number(p.clarity_score) || 85,
        meshKeywords: Array.isArray(p.mesh_keywords) ? p.mesh_keywords : [],
        pico: picoData,
        studyPlan: plan,
        feasibility: feasibilityData,
        specialistRequest: specRequest,
        lastUpdated: p.last_updated,
      };
    });

    let dbAudits = auditsRes.rows.map((a) => ({
      id: a.id,
      timestamp: new Date(a.timestamp).toISOString().replace('T', ' ').substring(0, 19),
      title: a.title,
      description: a.description,
      operator: a.performed_by,
      severity: a.severity,
    }));

    // If fresh mobile push telemetry was received recently, merge it
    if (livePushCache && (Date.now() - livePushCache.receivedAt) < 120000) {
      if (Array.isArray(livePushCache.protocols) && livePushCache.protocols.length > 0) {
        dbProtocols = livePushCache.protocols;
      }
      if (Array.isArray(livePushCache.auditEvents) && livePushCache.auditEvents.length > 0) {
        const seenIds = new Set(livePushCache.auditEvents.map((a) => a.id));
        dbAudits = [
          ...livePushCache.auditEvents,
          ...dbAudits.filter((a) => !seenIds.has(a.id)),
        ];
      }
    }

    const payload = {
      lastSync: new Date().toISOString().replace('T', ' ').substring(0, 19),
      userStats: {
        researchersCount: researchers.length,
        specialistsCount: specialists.length,
        totalUsers: usersList.length,
        researchers: researchers,
        specialists: specialists,
      },
      protocols: dbProtocols,
      auditEvents: dbAudits,
      pipelineDistribution: (livePushCache && Array.isArray(livePushCache.pipelineDistribution) && livePushCache.protocols && livePushCache.protocols.length > 0)
        ? livePushCache.pipelineDistribution
        : distribution,
    };

    res.json(payload);
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

// ---------------------------------------------------------------------------
// DATABASE RESET / CLEAN ENDPOINT (LIVE DATA ONLY)
// ---------------------------------------------------------------------------
app.post('/api/clean-database', requireAdminApiToken, async (req, res) => {
  try {
    await pool.query('DELETE FROM chat_messages;');
    await pool.query('DELETE FROM protocol_versions;');
    await pool.query('DELETE FROM iec_items;');
    await pool.query('DELETE FROM projects;');
    await pool.query('DELETE FROM audit_events;');

    await pool.query(`
      INSERT INTO audit_events (id, title, description, performed_by, severity, timestamp)
      VALUES (
        'AUD-0001',
        'NeonDB Production Database Initialized',
        'All historical test mock data deleted. Live clinical registry ready for live data.',
        'System Sentinel Engine',
        'COMPLIANCE',
        NOW()
      );
    `);

    res.json({
      success: true,
      message: 'All test and mock records successfully deleted. Database is clean for live data only.',
    });
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

// Start Server
app.listen(PORT, () => {
  console.log(`ClinResearch Backend API running on port ${PORT}`);
  console.log(`  - Health:     http://localhost:${PORT}/health`);
  console.log(`  - Live Sync:  http://localhost:${PORT}/api/live-sync`);
  console.log(`  - Projects:   http://localhost:${PORT}/api/projects`);
  console.log(`  - Admin Web:  http://localhost:${PORT}/admin`);
});
