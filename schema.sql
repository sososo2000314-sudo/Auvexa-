PRAGMA foreign_keys = ON;
CREATE TABLE IF NOT EXISTS users (
 id TEXT PRIMARY KEY, username TEXT NOT NULL UNIQUE, password_hash TEXT NOT NULL,
 created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
);
CREATE TABLE IF NOT EXISTS sessions (
 token_hash TEXT PRIMARY KEY, user_id TEXT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
 expires_at TEXT NOT NULL, created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
);
CREATE TABLE IF NOT EXISTS user_settings (
 user_id TEXT PRIMARY KEY REFERENCES users(id) ON DELETE CASCADE,
 prefecture TEXT NOT NULL DEFAULT '', municipality TEXT NOT NULL DEFAULT '',
 device TEXT NOT NULL DEFAULT 'phone', role TEXT NOT NULL DEFAULT 'viewer',
 setup_done INTEGER NOT NULL DEFAULT 0
);
CREATE TABLE IF NOT EXISTS channels (
 id TEXT PRIMARY KEY, owner_id TEXT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
 channel_number INTEGER NOT NULL, name TEXT NOT NULL, description TEXT NOT NULL DEFAULT '',
 created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP, UNIQUE(owner_id, channel_number)
);
CREATE TABLE IF NOT EXISTS news (
 id TEXT PRIMARY KEY, channel_id TEXT NOT NULL REFERENCES channels(id) ON DELETE CASCADE,
 owner_id TEXT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
 title TEXT NOT NULL, description TEXT NOT NULL DEFAULT '', closing_message TEXT NOT NULL DEFAULT '',
 media_key TEXT NOT NULL, media_type TEXT NOT NULL DEFAULT 'video/mp4',
 duration_seconds INTEGER NOT NULL DEFAULT 0, scheduled_start TEXT, scheduled_end TEXT,
 ended_at TEXT, status TEXT NOT NULL DEFAULT 'scheduled', is_emergency INTEGER NOT NULL DEFAULT 0,
 moderation_status TEXT NOT NULL DEFAULT 'approved', created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
);
CREATE INDEX IF NOT EXISTS idx_news_schedule ON news(channel_id,scheduled_start,scheduled_end);
CREATE INDEX IF NOT EXISTS idx_news_expiry ON news(ended_at,status);
CREATE TABLE IF NOT EXISTS emergency_reports (
 id TEXT PRIMARY KEY, news_id TEXT NOT NULL REFERENCES news(id) ON DELETE CASCADE,
 submitted_by TEXT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
 review_status TEXT NOT NULL DEFAULT 'pending', reviewed_at TEXT,
 created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
);