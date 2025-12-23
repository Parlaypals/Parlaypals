-- Parlay Pals Database Schema
-- PostgreSQL 15+

-- Enable UUID extension
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- ============================================
-- USERS & AUTHENTICATION
-- ============================================

CREATE TABLE users (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    username VARCHAR(50) UNIQUE NOT NULL,
    email VARCHAR(255) UNIQUE NOT NULL,
    password_hash VARCHAR(255) NOT NULL,
    age_verified BOOLEAN DEFAULT FALSE NOT NULL,
    age_verification_method VARCHAR(50), -- 'id_scan', 'age_verification_service', 'manual_review'
    age_verification_timestamp TIMESTAMP,
    betting_unit_size DECIMAL(10, 2) NOT NULL CHECK (betting_unit_size > 0),
    favorite_teams JSONB DEFAULT '[]'::jsonb, -- Array of team objects
    privacy_setting VARCHAR(20) DEFAULT 'public' CHECK (privacy_setting IN ('public', 'private', 'friends_only')),
    profile_picture_url TEXT,
    bio TEXT,
    created_at TIMESTAMP DEFAULT NOW(),
    updated_at TIMESTAMP DEFAULT NOW(),
    last_login TIMESTAMP,
    is_active BOOLEAN DEFAULT TRUE,
    email_verified BOOLEAN DEFAULT FALSE,
    email_verification_token VARCHAR(255),
    
    CONSTRAINT username_length CHECK (char_length(username) >= 3 AND char_length(username) <= 50),
    CONSTRAINT email_format CHECK (email ~* '^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$')
);

CREATE INDEX idx_users_username ON users(username);
CREATE INDEX idx_users_email ON users(email);
CREATE INDEX idx_users_age_verified ON users(age_verified) WHERE age_verified = TRUE;
CREATE INDEX idx_users_active ON users(is_active) WHERE is_active = TRUE;

-- ============================================
-- POSTS & BETTING DATA
-- ============================================

CREATE TABLE posts (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    post_time TIMESTAMP DEFAULT NOW() NOT NULL,
    status VARCHAR(20) DEFAULT 'pending' CHECK (status IN ('pending', 'won', 'lost', 'void', 'push')),
    total_odds DECIMAL(10, 4) NOT NULL CHECK (total_odds >= 1.0),
    wager_amount_currency DECIMAL(10, 2) NOT NULL, -- Original monetary wager
    wager_amount_units DECIMAL(10, 4) NOT NULL, -- Calculated: wager_amount_currency / user.betting_unit_size
    potential_payout_units DECIMAL(10, 4), -- wager_amount_units * total_odds
    actual_payout_units DECIMAL(10, 4), -- Filled when status = 'won'
    description TEXT,
    call_your_shot_badge VARCHAR(50), -- 'hot_take', 'lock', 'fade', 'long_shot', etc.
    sport VARCHAR(50) NOT NULL, -- 'NFL', 'NBA', 'MLB', 'NHL', 'Soccer', etc.
    game_start_time TIMESTAMP NOT NULL, -- Critical for leaderboard eligibility
    is_leaderboard_eligible BOOLEAN DEFAULT TRUE, -- Set to FALSE if posted after game_start_time
    image_url TEXT, -- For AI Entry feature
    ai_extracted BOOLEAN DEFAULT FALSE, -- True if created via AI Entry
    created_at TIMESTAMP DEFAULT NOW(),
    updated_at TIMESTAMP DEFAULT NOW(),
    
    CONSTRAINT post_before_game CHECK (post_time <= game_start_time OR is_leaderboard_eligible = FALSE)
);

CREATE INDEX idx_posts_user_id ON posts(user_id);
CREATE INDEX idx_posts_status ON posts(status);
CREATE INDEX idx_posts_post_time ON posts(post_time DESC);
CREATE INDEX idx_posts_game_start_time ON posts(game_start_time);
CREATE INDEX idx_posts_sport ON posts(sport);
CREATE INDEX idx_posts_leaderboard_eligible ON posts(is_leaderboard_eligible) WHERE is_leaderboard_eligible = TRUE;
CREATE INDEX idx_posts_user_status ON posts(user_id, status);
CREATE INDEX idx_posts_user_sport ON posts(user_id, sport);

CREATE TABLE post_legs (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    post_id UUID NOT NULL REFERENCES posts(id) ON DELETE CASCADE,
    leg_order INTEGER NOT NULL, -- Order in the parlay (1, 2, 3, ...)
    player_or_team_name VARCHAR(255) NOT NULL,
    bet_type VARCHAR(50) NOT NULL, -- 'ML', 'O/U_Yards', 'Anytime_TD', 'Spread', 'Total', etc.
    bet_value DECIMAL(10, 2), -- For O/U (e.g., 45.5), Spread (e.g., -7.5)
    leg_odds DECIMAL(10, 4) NOT NULL CHECK (leg_odds >= 1.0),
    leg_status VARCHAR(20) DEFAULT 'pending' CHECK (leg_status IN ('pending', 'won', 'lost', 'void', 'push')),
    sport VARCHAR(50),
    game_date TIMESTAMP,
    created_at TIMESTAMP DEFAULT NOW(),
    
    UNIQUE(post_id, leg_order)
);

CREATE INDEX idx_post_legs_post_id ON post_legs(post_id);
CREATE INDEX idx_post_legs_status ON post_legs(leg_status);

-- ============================================
-- USER STATISTICS
-- ============================================

CREATE TABLE user_stats (
    user_id UUID PRIMARY KEY REFERENCES users(id) ON DELETE CASCADE,
    
    -- Lifetime Stats (Units)
    total_units_wagered DECIMAL(12, 4) DEFAULT 0,
    total_units_won DECIMAL(12, 4) DEFAULT 0,
    total_units_lost DECIMAL(12, 4) DEFAULT 0,
    net_units_pl DECIMAL(12, 4) DEFAULT 0, -- Profit/Loss in units
    roi_percentage DECIMAL(5, 2) DEFAULT 0, -- (net_units_pl / total_units_wagered) * 100
    hit_accuracy_percentage DECIMAL(5, 2) DEFAULT 0, -- (wins / total_resolved) * 100
    total_posts INT DEFAULT 0,
    total_wins INT DEFAULT 0,
    total_losses INT DEFAULT 0,
    total_pushes INT DEFAULT 0,
    longest_win_streak INT DEFAULT 0,
    longest_loss_streak INT DEFAULT 0,
    current_streak INT DEFAULT 0,
    current_streak_type VARCHAR(10), -- 'win' or 'loss'
    longest_odds_hit DECIMAL(10, 4) DEFAULT 0,
    
    -- Sport-specific stats (JSONB for flexibility)
    sport_stats JSONB DEFAULT '{}'::jsonb, -- { "NFL": { "units_won": 10.5, "roi": 15.2 }, ... }
    
    -- Time-based stats (for leaderboards)
    weekly_units_won DECIMAL(12, 4) DEFAULT 0,
    monthly_units_won DECIMAL(12, 4) DEFAULT 0,
    season_units_won DECIMAL(12, 4) DEFAULT 0,
    weekly_longest_odds DECIMAL(10, 4) DEFAULT 0,
    monthly_longest_odds DECIMAL(10, 4) DEFAULT 0,
    
    updated_at TIMESTAMP DEFAULT NOW()
);

CREATE INDEX idx_user_stats_net_units ON user_stats(net_units_pl DESC);
CREATE INDEX idx_user_stats_roi ON user_stats(roi_percentage DESC);
CREATE INDEX idx_user_stats_weekly_units ON user_stats(weekly_units_won DESC);
CREATE INDEX idx_user_stats_monthly_units ON user_stats(monthly_units_won DESC);

-- ============================================
-- SOCIAL FEATURES
-- ============================================

CREATE TABLE friendships (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    requester_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    addressee_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    status VARCHAR(20) DEFAULT 'pending' CHECK (status IN ('pending', 'accepted', 'blocked')),
    created_at TIMESTAMP DEFAULT NOW(),
    updated_at TIMESTAMP DEFAULT NOW(),
    
    UNIQUE(requester_id, addressee_id),
    CHECK (requester_id != addressee_id)
);

CREATE INDEX idx_friendships_requester ON friendships(requester_id, status);
CREATE INDEX idx_friendships_addressee ON friendships(addressee_id, status);
CREATE INDEX idx_friendships_accepted ON friendships(requester_id, addressee_id) WHERE status = 'accepted';

CREATE TABLE stud_banned_lists (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    target_user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    list_type VARCHAR(20) NOT NULL CHECK (list_type IN ('stud', 'banned')),
    created_at TIMESTAMP DEFAULT NOW(),
    
    UNIQUE(user_id, target_user_id, list_type)
);

CREATE INDEX idx_stud_banned_user_id ON stud_banned_lists(user_id, list_type);
CREATE INDEX idx_stud_banned_target ON stud_banned_lists(target_user_id);

-- ============================================
-- ENGAGEMENT
-- ============================================

CREATE TABLE post_likes (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    post_id UUID NOT NULL REFERENCES posts(id) ON DELETE CASCADE,
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    created_at TIMESTAMP DEFAULT NOW(),
    
    UNIQUE(post_id, user_id)
);

CREATE INDEX idx_post_likes_post_id ON post_likes(post_id);
CREATE INDEX idx_post_likes_user_id ON post_likes(user_id);

CREATE TABLE post_comments (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    post_id UUID NOT NULL REFERENCES posts(id) ON DELETE CASCADE,
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    parent_comment_id UUID REFERENCES post_comments(id) ON DELETE CASCADE, -- For replies
    content TEXT NOT NULL,
    created_at TIMESTAMP DEFAULT NOW(),
    updated_at TIMESTAMP DEFAULT NOW(),
    is_deleted BOOLEAN DEFAULT FALSE
);

CREATE INDEX idx_post_comments_post_id ON post_comments(post_id);
CREATE INDEX idx_post_comments_user_id ON post_comments(user_id);
CREATE INDEX idx_post_comments_parent ON post_comments(parent_comment_id);

-- ============================================
-- AI ENTRY
-- ============================================

CREATE TABLE ai_extractions (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    upload_id UUID UNIQUE NOT NULL,
    image_url TEXT NOT NULL,
    status VARCHAR(20) DEFAULT 'processing' CHECK (status IN ('processing', 'completed', 'failed', 'requires_review')),
    extracted_data JSONB,
    confidence_scores JSONB,
    requires_review BOOLEAN DEFAULT FALSE,
    error_message TEXT,
    created_at TIMESTAMP DEFAULT NOW(),
    completed_at TIMESTAMP
);

CREATE INDEX idx_ai_extractions_user_id ON ai_extractions(user_id);
CREATE INDEX idx_ai_extractions_status ON ai_extractions(status);
CREATE INDEX idx_ai_extractions_upload_id ON ai_extractions(upload_id);

-- ============================================
-- NOTIFICATIONS
-- ============================================

CREATE TABLE notifications (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    type VARCHAR(50) NOT NULL, -- 'friend_post', 'favorite_team_reminder', 'post_result', 'friend_request', etc.
    title VARCHAR(255) NOT NULL,
    body TEXT NOT NULL,
    data JSONB, -- Additional payload data
    read BOOLEAN DEFAULT FALSE,
    sent_at TIMESTAMP,
    created_at TIMESTAMP DEFAULT NOW()
);

CREATE INDEX idx_notifications_user_id ON notifications(user_id, read, created_at DESC);
CREATE INDEX idx_notifications_type ON notifications(type);
CREATE INDEX idx_notifications_unread ON notifications(user_id, read) WHERE read = FALSE;

CREATE TABLE notification_settings (
    user_id UUID PRIMARY KEY REFERENCES users(id) ON DELETE CASCADE,
    friend_post_enabled BOOLEAN DEFAULT TRUE,
    favorite_team_reminder_enabled BOOLEAN DEFAULT TRUE,
    post_result_enabled BOOLEAN DEFAULT TRUE,
    friend_request_enabled BOOLEAN DEFAULT TRUE,
    comment_on_post_enabled BOOLEAN DEFAULT TRUE,
    like_on_post_enabled BOOLEAN DEFAULT FALSE,
    push_notifications_enabled BOOLEAN DEFAULT TRUE,
    email_notifications_enabled BOOLEAN DEFAULT FALSE,
    updated_at TIMESTAMP DEFAULT NOW()
);

-- ============================================
-- GAME SCHEDULES (for reminders)
-- ============================================

CREATE TABLE game_schedules (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    sport VARCHAR(50) NOT NULL,
    home_team VARCHAR(255) NOT NULL,
    away_team VARCHAR(255) NOT NULL,
    game_start_time TIMESTAMP NOT NULL,
    league VARCHAR(50),
    season VARCHAR(20),
    created_at TIMESTAMP DEFAULT NOW(),
    
    UNIQUE(sport, home_team, away_team, game_start_time)
);

CREATE INDEX idx_game_schedules_start_time ON game_schedules(game_start_time);
CREATE INDEX idx_game_schedules_teams ON game_schedules(home_team, away_team);
CREATE INDEX idx_game_schedules_sport ON game_schedules(sport, game_start_time);

-- ============================================
-- TRIGGERS
-- ============================================

-- Update updated_at timestamp
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;
END;
$$ language 'plpgsql';

CREATE TRIGGER update_users_updated_at BEFORE UPDATE ON users
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_posts_updated_at BEFORE UPDATE ON posts
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_friendships_updated_at BEFORE UPDATE ON friendships
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

-- ============================================
-- VIEWS (for common queries)
-- ============================================

-- View for active friendships
CREATE VIEW active_friendships AS
SELECT 
    f.id,
    f.requester_id,
    f.addressee_id,
    f.status,
    f.created_at,
    u1.username AS requester_username,
    u2.username AS addressee_username
FROM friendships f
JOIN users u1 ON f.requester_id = u1.id
JOIN users u2 ON f.addressee_id = u2.id
WHERE f.status = 'accepted';

-- View for post engagement counts
CREATE VIEW post_engagement AS
SELECT 
    p.id AS post_id,
    COUNT(DISTINCT pl.id) AS likes_count,
    COUNT(DISTINCT pc.id) AS comments_count
FROM posts p
LEFT JOIN post_likes pl ON p.id = pl.post_id
LEFT JOIN post_comments pc ON p.id = pc.post_id AND pc.is_deleted = FALSE
GROUP BY p.id;

