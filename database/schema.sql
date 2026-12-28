
CREATE EXTENSION IF NOT EXISTS pgcrypto;

CREATE TABLE users (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    username VARCHAR(100) NOT NULL,
    email VARCHAR(255) UNIQUE NOT NULL,
    password_hash TEXT NOT NULL,
    role VARCHAR(20) DEFAULT 'player',
    created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE TABLE levels (
    id SERIAL PRIMARY KEY,
    title VARCHAR(150) NOT NULL,
    description TEXT,
    difficulty VARCHAR(20) DEFAULT 'easy',
    layout JSONB NOT NULL,
    settings JSONB NOT NULL,
    status VARCHAR(20) DEFAULT 'draft',
    sort_order INTEGER DEFAULT 1,
    version INTEGER DEFAULT 1,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE TABLE level_versions (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    level_id INTEGER REFERENCES levels(id),
    version INTEGER NOT NULL,
    layout JSONB NOT NULL,
    settings JSONB NOT NULL,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    UNIQUE(level_id, version)
);

CREATE TABLE player_progress (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID REFERENCES users(id) ON DELETE CASCADE,
    level_id INTEGER REFERENCES levels(id),
    unlocked BOOLEAN DEFAULT FALSE,
    completed BOOLEAN DEFAULT FALSE,
    best_score INTEGER DEFAULT 0,
    stars INTEGER DEFAULT 0,
    updated_at TIMESTAMPTZ DEFAULT NOW(),
    UNIQUE(user_id, level_id)
);

CREATE TABLE level_attempts (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID REFERENCES users(id),
    level_id INTEGER REFERENCES levels(id),
    score INTEGER NOT NULL,
    shots_used INTEGER NOT NULL,
    result VARCHAR(20) NOT NULL,
    created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX idx_levels_status_order
ON levels(status, sort_order);

CREATE INDEX idx_progress_user
ON player_progress(user_id);

CREATE INDEX idx_attempts_user_level
ON level_attempts(user_id, level_id);
