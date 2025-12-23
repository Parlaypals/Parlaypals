# Parlay Pals - Complete Technical Development Plan

## Executive Summary

Parlay Pals is a social media platform that allows users to share and track bets they've placed elsewhere. The platform uses **Units** (not monetary values) for all performance tracking and leaderboards to maintain its status as a social platform, not a gambling service.

---

## I. Recommended Tech Stack

### 1. Mobile Framework

**Recommendation: React Native with Expo**

**Rationale:**
- **Cross-platform development:** Single codebase for iOS and Android
- **Rapid development:** Hot reload, extensive component library
- **Strong ecosystem:** Rich third-party libraries for social features, image processing, and real-time updates
- **Performance:** Near-native performance with optimized rendering
- **Push notifications:** Built-in support via Expo Notifications
- **Image handling:** Excellent libraries for camera integration and image processing

**Alternative Considerations:**
- **Flutter:** Strong performance, but smaller ecosystem for social media features
- **Native (Swift/Kotlin):** Maximum performance but requires separate codebases

### 2. Backend/API

**Recommendation: Node.js with Express.js + TypeScript**

**Rationale:**
- **JavaScript ecosystem:** Shared language with React Native frontend
- **Real-time capabilities:** Excellent WebSocket support (Socket.io)
- **Scalability:** Horizontal scaling with Node.js clusters or microservices
- **Rich ecosystem:** Extensive npm packages for social features, Redis integration, image processing
- **Type safety:** TypeScript ensures robust API contracts
- **Performance:** Non-blocking I/O ideal for high-concurrency social media workloads

**Architecture Pattern:** RESTful API with WebSocket support for real-time features

**Alternative Considerations:**
- **Python/Django:** Strong for AI/ML integration, but slower for high-concurrency scenarios
- **Go:** Excellent performance, but smaller ecosystem for rapid development

### 3. Database (Primary)

**Recommendation: PostgreSQL 15+**

**Rationale:**
- **ACID compliance:** Critical for financial calculations and user data integrity
- **Complex relationships:** Excellent support for social graph queries (friends, followers, posts)
- **JSON support:** Native JSONB for flexible schema (favorite_teams array, legs array)
- **Full-text search:** Built-in search capabilities for user discovery
- **Scalability:** Horizontal scaling with read replicas, partitioning for large tables
- **Advanced features:** Window functions for leaderboard calculations, triggers for real-time updates

**Schema Design:**
- Normalized relational structure for core entities
- JSONB columns for flexible, nested data (legs, favorite_teams)
- Proper indexing strategy for social graph queries

### 4. Database (Secondary/Cache)

**Recommendation: Redis 7+**

**Rationale:**
- **Real-time leaderboards:** Sorted Sets (ZSET) provide O(log N) operations for leaderboard management
- **Caching:** Reduce database load for frequently accessed data (user profiles, feed posts)
- **Session management:** Store JWT tokens and user sessions
- **Pub/Sub:** Real-time notification delivery
- **Rate limiting:** Prevent API abuse
- **Temporary data:** Store pending AI processing jobs, notification queues

**Use Cases:**
- Leaderboard rankings (weekly/monthly/season)
- User feed caching
- Real-time notification queues
- Rate limiting counters
- Session storage

### 5. AI/OCR Service

**Recommendation: Google Cloud Vision API + OpenAI GPT-4 Vision (Hybrid Approach)**

**Rationale:**
- **Google Cloud Vision API:** Excellent OCR for structured bet slip extraction
- **OpenAI GPT-4 Vision:** Superior for understanding context, handling various bet slip formats, and extracting complex relationships
- **Fallback strategy:** Use Vision API for initial extraction, GPT-4 for validation and complex parsing
- **Cost optimization:** Use Vision API for simple cases, GPT-4 for complex/ambiguous slips

**Alternative Considerations:**
- **AWS Textract:** Strong OCR but less flexible for varied formats
- **Azure Computer Vision:** Good alternative to Google Vision
- **Custom ML model:** Long-term consideration for cost optimization

**Integration Strategy:**
- Image upload → S3/Cloud Storage
- Trigger async processing job
- OCR extraction → Validation → Database storage
- Return extracted data to user for confirmation

---

## II. Core Feature Breakdown & Data Modeling

### 1. Onboarding and Unit Conversion Schema

#### User Schema (PostgreSQL)

```sql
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
    
    -- Indexes
    CONSTRAINT username_length CHECK (char_length(username) >= 3 AND char_length(username) <= 50),
    CONSTRAINT email_format CHECK (email ~* '^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$')
);

CREATE INDEX idx_users_username ON users(username);
CREATE INDEX idx_users_email ON users(email);
CREATE INDEX idx_users_age_verified ON users(age_verified) WHERE age_verified = TRUE;
```

**Favorite Teams JSONB Structure:**
```json
[
  {
    "team_id": "nfl-chiefs",
    "team_name": "Kansas City Chiefs",
    "sport": "NFL",
    "league": "NFL"
  },
  {
    "team_id": "nba-lakers",
    "team_name": "Los Angeles Lakers",
    "sport": "NBA",
    "league": "NBA"
  }
]
```

#### Age Verification Strategy

**Recommended Approach: Multi-Tier Verification System**

1. **Tier 1: Self-Declaration (Initial)**
   - User declares age during signup
   - Account created with `age_verified = FALSE`
   - Limited functionality until verified

2. **Tier 2: ID Verification Service (Primary)**
   - Integration with **Jumio**, **Onfido**, or **Veriff**
   - User uploads government-issued ID
   - Automated verification via AI/ML
   - Updates `age_verified = TRUE` upon successful verification
   - Stores verification metadata in `age_verification_method` and `age_verification_timestamp`

3. **Tier 3: Manual Review (Fallback)**
   - For failed automated verifications
   - Human review team validates ID documents
   - Compliance with regional regulations (21+ in US, 18+ in other regions)

**Implementation:**
- **API Endpoint:** `POST /api/v1/auth/verify-age`
- **Webhook:** Receive verification results from third-party service
- **Compliance:** Store verification records for audit (GDPR/CCPA compliant)
- **Privacy:** Encrypt and securely store ID images (delete after verification)

**Legal Considerations:**
- Comply with regional age restrictions
- Store verification records for compliance audits
- Implement geolocation-based age requirements
- Regular re-verification for accounts flagged for suspicious activity

### 2. Post Schema and Logic

#### Post Schema (PostgreSQL)

```sql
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
    
    -- Indexes for performance
    CONSTRAINT post_before_game CHECK (post_time <= game_start_time OR is_leaderboard_eligible = FALSE)
);

CREATE INDEX idx_posts_user_id ON posts(user_id);
CREATE INDEX idx_posts_status ON posts(status);
CREATE INDEX idx_posts_post_time ON posts(post_time DESC);
CREATE INDEX idx_posts_game_start_time ON posts(game_start_time);
CREATE INDEX idx_posts_sport ON posts(sport);
CREATE INDEX idx_posts_leaderboard_eligible ON posts(is_leaderboard_eligible) WHERE is_leaderboard_eligible = TRUE;
CREATE INDEX idx_posts_user_status ON posts(user_id, status);
```

#### Leg Schema (PostgreSQL)

```sql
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
    
    -- Ensure unique leg order per post
    UNIQUE(post_id, leg_order)
);

CREATE INDEX idx_post_legs_post_id ON post_legs(post_id);
CREATE INDEX idx_post_legs_status ON post_legs(leg_status);
```

#### Post Logic Implementation

**Backend Calculation Logic (Node.js/Express):**

```javascript
// Pseudo-code for post creation endpoint
async function createPost(req, res) {
  const { user_id, wager_amount_currency, legs, game_start_time, ...otherFields } = req.body;
  
  // 1. Fetch user to get betting_unit_size
  const user = await db.users.findById(user_id);
  if (!user) throw new Error('User not found');
  
  // 2. Calculate wager_amount_units
  const wager_amount_units = wager_amount_currency / user.betting_unit_size;
  
  // 3. Calculate total_odds (multiply all leg odds)
  const total_odds = legs.reduce((acc, leg) => acc * parseFloat(leg.leg_odds), 1);
  
  // 4. Calculate potential_payout_units
  const potential_payout_units = wager_amount_units * total_odds;
  
  // 5. Check if post is before game start (leaderboard eligibility)
  const post_time = new Date();
  const game_start = new Date(game_start_time);
  const is_leaderboard_eligible = post_time < game_start;
  
  // 6. Create post transaction
  const post = await db.transaction(async (trx) => {
    const [newPost] = await trx.posts.insert({
      user_id,
      wager_amount_currency,
      wager_amount_units,
      total_odds,
      potential_payout_units,
      game_start_time: game_start,
      is_leaderboard_eligible,
      post_time,
      ...otherFields
    });
    
    // Insert legs
    const legInserts = legs.map((leg, index) => ({
      post_id: newPost.id,
      leg_order: index + 1,
      ...leg
    }));
    await trx.post_legs.insert(legInserts);
    
    return newPost;
  });
  
  // 7. Update Redis leaderboard cache (async)
  if (is_leaderboard_eligible) {
    await updateLeaderboardCache(post);
  }
  
  // 8. Trigger friend post notifications (async)
  await triggerFriendNotifications(user_id, post.id);
  
  return res.json({ post });
}
```

**Critical Business Rules:**
- `wager_amount_units` is **always** calculated server-side (never trust client)
- Posts posted after `game_start_time` are marked `is_leaderboard_eligible = FALSE`
- Total odds calculated by multiplying all leg odds
- Post status updates trigger leaderboard recalculations

### 3. Real-Time Stats and Leaderboard Engine

#### User Stats Schema (PostgreSQL)

```sql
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
```

#### Redis Leaderboard Structure

**Redis Sorted Sets (ZSET) for Real-Time Leaderboards:**

```
Key Pattern: leaderboard:{type}:{period}:{sport?}

Examples:
- leaderboard:units_won:weekly
- leaderboard:units_won:monthly
- leaderboard:units_won:season:nfl
- leaderboard:longest_odds:weekly
- leaderboard:longest_odds:monthly
- leaderboard:roi:all_time
- leaderboard:hit_accuracy:all_time
```

**Redis Implementation:**

```javascript
// Update leaderboard when post status changes
async function updateLeaderboardOnPostResult(post) {
  if (!post.is_leaderboard_eligible) return;
  
  const user = await db.users.findById(post.user_id);
  const stats = await db.user_stats.findByUserId(post.user_id);
  
  // Calculate current week/month boundaries
  const now = new Date();
  const weekStart = getWeekStart(now);
  const monthStart = getMonthStart(now);
  const seasonStart = getSeasonStart(now, post.sport);
  
  if (post.status === 'won') {
    const unitsWon = post.actual_payout_units - post.wager_amount_units;
    
    // Update weekly leaderboard
    await redis.zincrby(
      `leaderboard:units_won:weekly:${weekStart.toISOString()}`,
      unitsWon,
      user.id
    );
    
    // Update monthly leaderboard
    await redis.zincrby(
      `leaderboard:units_won:monthly:${monthStart.toISOString()}`,
      unitsWon,
      user.id
    );
    
    // Update sport-specific season leaderboard
    await redis.zincrby(
      `leaderboard:units_won:season:${post.sport}:${seasonStart.toISOString()}`,
      unitsWon,
      user.id
    );
    
    // Update longest odds leaderboard
    if (post.total_odds > stats.weekly_longest_odds) {
      await redis.zadd(
        `leaderboard:longest_odds:weekly:${weekStart.toISOString()}`,
        post.total_odds,
        user.id
      );
    }
  }
  
  // Update PostgreSQL stats table
  await recalculateUserStats(post.user_id);
}

// Get leaderboard
async function getLeaderboard(type, period, sport = null, limit = 100) {
  const key = sport 
    ? `leaderboard:${type}:${period}:${sport}`
    : `leaderboard:${type}:${period}`;
  
  // Get top N users with scores
  const rankings = await redis.zrevrange(key, 0, limit - 1, 'WITHSCORES');
  
  // Fetch user details from PostgreSQL
  const userIds = rankings.filter((_, i) => i % 2 === 0);
  const users = await db.users.findByIds(userIds);
  
  return rankings.map((item, index) => {
    if (index % 2 === 0) {
      const userId = item;
      const score = parseFloat(rankings[index + 1]);
      const user = users.find(u => u.id === userId);
      return { user, score, rank: Math.floor(index / 2) + 1 };
    }
  }).filter(Boolean);
}
```

**Stats Recalculation Logic:**

```javascript
async function recalculateUserStats(userId) {
  const posts = await db.posts.findResolvedByUserId(userId);
  
  const stats = {
    total_units_wagered: 0,
    total_units_won: 0,
    total_units_lost: 0,
    total_wins: 0,
    total_losses: 0,
    total_pushes: 0,
    sport_stats: {},
    longest_odds_hit: 0,
    longest_win_streak: 0,
    longest_loss_streak: 0,
    current_streak: 0,
    current_streak_type: null
  };
  
  let currentStreak = 0;
  let currentStreakType = null;
  let maxWinStreak = 0;
  let maxLossStreak = 0;
  
  for (const post of posts) {
    stats.total_units_wagered += post.wager_amount_units;
    
    if (post.status === 'won') {
      const unitsWon = post.actual_payout_units - post.wager_amount_units;
      stats.total_units_won += unitsWon;
      stats.total_wins++;
      
      if (post.total_odds > stats.longest_odds_hit) {
        stats.longest_odds_hit = post.total_odds;
      }
      
      // Streak calculation
      if (currentStreakType === 'win') {
        currentStreak++;
      } else {
        currentStreak = 1;
        currentStreakType = 'win';
      }
      maxWinStreak = Math.max(maxWinStreak, currentStreak);
      
    } else if (post.status === 'lost') {
      stats.total_units_lost += post.wager_amount_units;
      stats.total_losses++;
      
      if (currentStreakType === 'loss') {
        currentStreak++;
      } else {
        currentStreak = 1;
        currentStreakType = 'loss';
      }
      maxLossStreak = Math.max(maxLossStreak, currentStreak);
      
    } else if (post.status === 'push') {
      stats.total_pushes++;
      currentStreak = 0;
      currentStreakType = null;
    }
    
    // Sport-specific stats
    if (!stats.sport_stats[post.sport]) {
      stats.sport_stats[post.sport] = {
        units_won: 0,
        units_lost: 0,
        wins: 0,
        losses: 0
      };
    }
    
    if (post.status === 'won') {
      stats.sport_stats[post.sport].units_won += (post.actual_payout_units - post.wager_amount_units);
      stats.sport_stats[post.sport].wins++;
    } else if (post.status === 'lost') {
      stats.sport_stats[post.sport].units_lost += post.wager_amount_units;
      stats.sport_stats[post.sport].losses++;
    }
  }
  
  stats.net_units_pl = stats.total_units_won - stats.total_units_lost;
  stats.roi_percentage = stats.total_units_wagered > 0 
    ? (stats.net_units_pl / stats.total_units_wagered) * 100 
    : 0;
  
  const totalResolved = stats.total_wins + stats.total_losses;
  stats.hit_accuracy_percentage = totalResolved > 0 
    ? (stats.total_wins / totalResolved) * 100 
    : 0;
  
  stats.longest_win_streak = maxWinStreak;
  stats.longest_loss_streak = maxLossStreak;
  stats.current_streak = currentStreak;
  stats.current_streak_type = currentStreakType;
  stats.total_posts = posts.length;
  
  // Update database
  await db.user_stats.upsert(userId, stats);
  
  return stats;
}
```

### 4. AI Entry Feature (Image Processing)

#### AI Entry Flow Architecture

```
User Flow:
1. User selects "AI Entry" option
2. User takes/uploads bet slip image
3. Image uploaded to S3/Cloud Storage
4. Backend triggers async processing job
5. AI service extracts data
6. Extracted data returned to user for confirmation
7. User confirms/edits and creates post
```

#### API Endpoints for AI Entry

**1. Upload Bet Slip Image**
```
POST /api/v1/posts/ai-entry/upload
Content-Type: multipart/form-data

Request Body:
- image: File (JPEG/PNG, max 10MB)
- user_id: UUID

Response:
{
  "upload_id": "uuid",
  "image_url": "https://s3.../bet-slip-123.jpg",
  "status": "processing"
}
```

**2. Process Bet Slip (Async)**
```
POST /api/v1/posts/ai-entry/process
Content-Type: application/json

Request Body:
{
  "upload_id": "uuid",
  "image_url": "https://s3.../bet-slip-123.jpg"
}

Response:
{
  "extraction_id": "uuid",
  "status": "processing",
  "estimated_completion": "2024-01-15T10:30:00Z"
}
```

**3. Get Extraction Results**
```
GET /api/v1/posts/ai-entry/results/:extraction_id

Response:
{
  "extraction_id": "uuid",
  "status": "completed",
  "extracted_data": {
    "wager_amount": 25.00,
    "total_odds": 4.50,
    "legs": [
      {
        "player_or_team_name": "Kansas City Chiefs",
        "bet_type": "ML",
        "leg_odds": 1.50
      },
      {
        "player_or_team_name": "Patrick Mahomes",
        "bet_type": "Anytime_TD",
        "leg_odds": 3.00
      }
    ],
    "sport": "NFL",
    "game_start_time": "2024-01-15T18:00:00Z",
    "confidence_scores": {
      "wager_amount": 0.95,
      "total_odds": 0.92,
      "legs": [0.98, 0.89]
    }
  },
  "requires_review": false
}
```

**4. Confirm and Create Post from AI Entry**
```
POST /api/v1/posts/ai-entry/confirm
Content-Type: application/json

Request Body:
{
  "extraction_id": "uuid",
  "user_id": "uuid",
  "confirmed_data": {
    // User can edit extracted data before confirming
    "wager_amount": 25.00,
    "legs": [...],
    "description": "User-added description",
    "call_your_shot_badge": "lock"
  }
}

Response:
{
  "post": { /* Post object */ },
  "message": "Post created successfully"
}
```

#### AI Processing Implementation

**Backend Service (Node.js):**

```javascript
const { OpenAI } = require('openai');
const vision = require('@google-cloud/vision');

class BetSlipExtractor {
  constructor() {
    this.openai = new OpenAI({ apiKey: process.env.OPENAI_API_KEY });
    this.visionClient = new vision.ImageAnnotatorClient();
  }
  
  async extractBetSlipData(imageUrl) {
    try {
      // Step 1: Use Google Vision API for initial OCR
      const [visionResult] = await this.visionClient.textDetection(imageUrl);
      const ocrText = visionResult.fullTextAnnotation?.text || '';
      
      // Step 2: Use GPT-4 Vision for structured extraction
      const extractionPrompt = `
        Extract betting information from this bet slip image.
        Return a JSON object with the following structure:
        {
          "wager_amount": number,
          "total_odds": number,
          "legs": [
            {
              "player_or_team_name": string,
              "bet_type": "ML" | "O/U_Yards" | "Anytime_TD" | "Spread" | "Total",
              "leg_odds": number,
              "bet_value": number (optional, for O/U and Spread)
            }
          ],
          "sport": string,
          "game_start_time": ISO 8601 datetime string
        }
        
        OCR Text from image:
        ${ocrText}
      `;
      
      const response = await this.openai.chat.completions.create({
        model: "gpt-4-vision-preview",
        messages: [
          {
            role: "user",
            content: [
              { type: "text", text: extractionPrompt },
              { type: "image_url", image_url: { url: imageUrl } }
            ]
          }
        ],
        response_format: { type: "json_object" },
        temperature: 0.1
      });
      
      const extractedData = JSON.parse(response.choices[0].message.content);
      
      // Step 3: Validate extracted data
      const validation = this.validateExtractedData(extractedData);
      
      return {
        ...extractedData,
        confidence_scores: validation.confidence,
        requires_review: validation.requiresReview
      };
      
    } catch (error) {
      throw new Error(`AI extraction failed: ${error.message}`);
    }
  }
  
  validateExtractedData(data) {
    const confidence = {};
    let requiresReview = false;
    
    // Validate wager amount
    if (data.wager_amount && data.wager_amount > 0 && data.wager_amount < 10000) {
      confidence.wager_amount = 0.9;
    } else {
      confidence.wager_amount = 0.5;
      requiresReview = true;
    }
    
    // Validate odds
    if (data.total_odds && data.total_odds >= 1.0 && data.total_odds <= 1000) {
      confidence.total_odds = 0.9;
    } else {
      confidence.total_odds = 0.5;
      requiresReview = true;
    }
    
    // Validate legs
    confidence.legs = data.legs?.map(leg => {
      if (leg.player_or_team_name && leg.bet_type && leg.leg_odds >= 1.0) {
        return 0.9;
      }
      requiresReview = true;
      return 0.5;
    }) || [];
    
    return { confidence, requiresReview };
  }
}

// Background job processor
async function processBetSlipImage(job) {
  const { upload_id, image_url } = job.data;
  const extractor = new BetSlipExtractor();
  
  try {
    const extractedData = await extractor.extractBetSlipData(image_url);
    
    // Store extraction results
    await db.ai_extractions.update(upload_id, {
      status: 'completed',
      extracted_data: extractedData,
      completed_at: new Date()
    });
    
    // Notify user via push notification
    await notificationService.send({
      user_id: job.data.user_id,
      type: 'ai_extraction_complete',
      data: { extraction_id: upload_id }
    });
    
  } catch (error) {
    await db.ai_extractions.update(upload_id, {
      status: 'failed',
      error_message: error.message
    });
  }
}
```

#### Database Schema for AI Extractions

```sql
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
```

---

## III. User Interface (UI) Mapping

### Screen-to-Endpoint Mapping

#### 1. Home Page (Feed)

**Screen Components:**
- Feed of posts from friends and followed users
- Post cards showing: user, bet details, status, engagement metrics
- Pull-to-refresh
- Infinite scroll pagination
- Filter options (sport, status, time range)

**API Endpoints:**

```
GET /api/v1/feed
Query Parameters:
  - user_id: UUID (required)
  - page: number (default: 1)
  - limit: number (default: 20)
  - sport: string (optional filter)
  - status: 'pending' | 'won' | 'lost' | 'all' (default: 'all')
  - time_range: 'today' | 'week' | 'month' | 'all' (default: 'all')

Response:
{
  "posts": [
    {
      "id": "uuid",
      "user": {
        "id": "uuid",
        "username": "string",
        "profile_picture_url": "string"
      },
      "post_time": "ISO 8601",
      "status": "pending",
      "total_odds": 4.50,
      "wager_amount_units": 2.5,
      "potential_payout_units": 11.25,
      "description": "string",
      "call_your_shot_badge": "lock",
      "sport": "NFL",
      "legs": [...],
      "engagement": {
        "likes_count": 10,
        "comments_count": 3,
        "shares_count": 1,
        "user_liked": false
      }
    }
  ],
  "pagination": {
    "page": 1,
    "limit": 20,
    "total": 150,
    "has_more": true
  }
}
```

**WebSocket Events (Real-time Updates):**
- `new_post` - When a friend posts
- `post_status_update` - When a post status changes
- `new_like` - When someone likes a post
- `new_comment` - When someone comments

#### 2. Leaderboard

**Screen Components:**
- Tab navigation: Weekly / Monthly / Season / All-Time
- Sport filter dropdown
- Leaderboard type selector: Units Won / Longest Odds / ROI / Hit Accuracy
- User ranking cards with stats
- Pull-to-refresh

**API Endpoints:**

```
GET /api/v1/leaderboard
Query Parameters:
  - type: 'units_won' | 'longest_odds' | 'roi' | 'hit_accuracy' (required)
  - period: 'weekly' | 'monthly' | 'season' | 'all_time' (required)
  - sport: string (optional, for season leaderboards)
  - limit: number (default: 100)
  - offset: number (default: 0)

Response:
{
  "leaderboard": [
    {
      "rank": 1,
      "user": {
        "id": "uuid",
        "username": "string",
        "profile_picture_url": "string"
      },
      "score": 45.5, // Units won, odds, ROI %, or accuracy %
      "stats": {
        "total_posts": 25,
        "wins": 15,
        "losses": 10
      }
    }
  ],
  "period": "weekly",
  "type": "units_won",
  "updated_at": "ISO 8601"
}
```

**WebSocket Events:**
- `leaderboard_update` - Real-time leaderboard position changes

#### 3. Create Post

**Screen Components:**
- Manual entry form
- AI Entry option (camera/upload)
- Leg builder (add/remove legs)
- Odds calculator (auto-calculates total odds)
- Unit conversion display (shows units based on user's unit size)
- Game start time picker
- Description input
- Badge selector
- Preview before posting

**API Endpoints:**

```
POST /api/v1/posts
Content-Type: application/json

Request Body:
{
  "user_id": "uuid",
  "wager_amount_currency": 25.00,
  "legs": [
    {
      "player_or_team_name": "Kansas City Chiefs",
      "bet_type": "ML",
      "leg_odds": 1.50
    },
    {
      "player_or_team_name": "Patrick Mahomes",
      "bet_type": "Anytime_TD",
      "leg_odds": 3.00
    }
  ],
  "game_start_time": "2024-01-15T18:00:00Z",
  "sport": "NFL",
  "description": "Lock of the week!",
  "call_your_shot_badge": "lock"
}

Response:
{
  "post": { /* Post object */ },
  "message": "Post created successfully"
}

PUT /api/v1/posts/:post_id
// Update post (only if status is 'pending' and before game start)

DELETE /api/v1/posts/:post_id
// Delete post (only if status is 'pending')
```

**AI Entry Endpoints:** (See Section II.4)

#### 4. Find Friends

**Screen Components:**
- Search bar (username, email)
- Suggested friends (based on mutual connections, favorite teams)
- Friend requests (incoming/outgoing)
- Recent users
- Contacts import (optional)

**API Endpoints:**

```
GET /api/v1/users/search
Query Parameters:
  - query: string (required, min 3 chars)
  - limit: number (default: 20)

Response:
{
  "users": [
    {
      "id": "uuid",
      "username": "string",
      "profile_picture_url": "string",
      "bio": "string",
      "mutual_friends_count": 5,
      "friendship_status": "none" | "pending_outgoing" | "pending_incoming" | "friends" | "blocked"
    }
  ]
}

POST /api/v1/friends/request
Request Body:
{
  "user_id": "uuid",
  "target_user_id": "uuid"
}

POST /api/v1/friends/accept
Request Body:
{
  "user_id": "uuid",
  "request_id": "uuid"
}

GET /api/v1/friends/suggestions
Query Parameters:
  - user_id: UUID (required)
  - limit: number (default: 10)

Response:
{
  "suggestions": [
    {
      "user": { /* User object */ },
      "reason": "mutual_friends" | "same_teams" | "location"
    }
  ]
}
```

**Friendship Schema:**

```sql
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
```

#### 5. Profile Page

**Screen Components:**
- User header (profile picture, username, bio)
- Stats overview (P&L, ROI, Hit Accuracy, Streak)
- Sport-specific stats tabs
- Post history (filterable by status, sport, time)
- Friend count and list
- Settings button
- Edit profile option (if own profile)

**API Endpoints:**

```
GET /api/v1/users/:user_id/profile
Response:
{
  "user": {
    "id": "uuid",
    "username": "string",
    "bio": "string",
    "profile_picture_url": "string",
    "privacy_setting": "public",
    "favorite_teams": [...],
    "created_at": "ISO 8601"
  },
  "stats": {
    "net_units_pl": 45.5,
    "roi_percentage": 18.2,
    "hit_accuracy_percentage": 65.0,
    "longest_win_streak": 8,
    "current_streak": 3,
    "current_streak_type": "win",
    "total_posts": 50,
    "sport_stats": {
      "NFL": { "units_won": 30.5, "roi": 20.1, "wins": 15, "losses": 8 },
      "NBA": { "units_won": 15.0, "roi": 12.5, "wins": 10, "losses": 5 }
    }
  },
  "friendship_status": "friends" | "none" | "pending" | "blocked",
  "friends_count": 25
}

GET /api/v1/users/:user_id/posts
Query Parameters:
  - page: number (default: 1)
  - limit: number (default: 20)
  - status: 'pending' | 'won' | 'lost' | 'all'
  - sport: string (optional)

Response:
{
  "posts": [ /* Post objects */ ],
  "pagination": { /* Pagination object */ }
}

PUT /api/v1/users/:user_id/profile
// Update own profile (requires authentication)
```

---

## IV. Backend Notifications Strategy

### Notification System Architecture

**Technology Stack:**
- **Push Notifications:** Firebase Cloud Messaging (FCM) for mobile
- **In-App Notifications:** WebSocket for real-time delivery
- **Scheduled Notifications:** Bull Queue (Redis-based job queue) with cron scheduling
- **Notification Storage:** PostgreSQL for notification history

### Notification Schema

```sql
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
```

### 1. Friend Post Notification

**Trigger:** Immediately when a friend posts a new bet

**Implementation:**

```javascript
// In post creation endpoint
async function createPost(req, res) {
  // ... post creation logic ...
  
  const post = await db.posts.create(postData);
  
  // Trigger friend notifications (async, non-blocking)
  await triggerFriendPostNotifications(post.user_id, post.id);
  
  return res.json({ post });
}

async function triggerFriendPostNotifications(userId, postId) {
  // 1. Get all friends of the user who posted
  const friends = await db.friendships.getAcceptedFriends(userId);
  
  // 2. Get post details for notification
  const post = await db.posts.findById(postId);
  const user = await db.users.findById(userId);
  
  // 3. Create notification records and send push notifications
  const notificationPromises = friends.map(async (friend) => {
    // Check if friend has notifications enabled for friend posts
    const settings = await db.notification_settings.findByUserId(friend.id);
    if (!settings.friend_post_enabled) return;
    
    // Create notification record
    const notification = await db.notifications.create({
      user_id: friend.id,
      type: 'friend_post',
      title: `${user.username} posted a new bet`,
      body: `${post.description || `${post.legs.length}-leg parlay`} • ${post.total_odds}x odds`,
      data: {
        post_id: postId,
        user_id: userId,
        username: user.username
      }
    });
    
    // Send push notification via FCM
    await fcmService.send({
      token: friend.fcm_token,
      notification: {
        title: notification.title,
        body: notification.body
      },
      data: {
        type: 'friend_post',
        post_id: postId,
        user_id: userId
      }
    });
    
    // Emit WebSocket event for real-time in-app notification
    await websocketService.emitToUser(friend.id, 'notification', {
      id: notification.id,
      type: notification.type,
      title: notification.title,
      body: notification.body,
      data: notification.data
    });
  });
  
  await Promise.all(notificationPromises);
}
```

**API Endpoint:**
```
POST /api/v1/notifications/mark-read
Request Body:
{
  "notification_id": "uuid" | ["uuid", "uuid", ...] // Single or array
}

POST /api/v1/notifications/mark-all-read
Request Body:
{
  "user_id": "uuid"
}
```

### 2. Favorite Team Reminder Notification

**Trigger:** Scheduled 3 hours before any of the user's favorite teams play

**Implementation:**

**Step 1: Game Schedule Integration**

```sql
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
```

**Step 2: Scheduled Job (Cron)**

```javascript
const Bull = require('bull');
const favoriteTeamReminderQueue = new Bull('favorite-team-reminders', {
  redis: { host: 'localhost', port: 6379 }
});

// Cron job runs every hour
cron.schedule('0 * * * *', async () => {
  const now = new Date();
  const threeHoursFromNow = new Date(now.getTime() + 3 * 60 * 60 * 1000);
  
  // Find games starting in 3 hours
  const upcomingGames = await db.game_schedules.findBetween(
    now,
    threeHoursFromNow
  );
  
  for (const game of upcomingGames) {
    // Find users who have this team as favorite
    const users = await db.users.findByFavoriteTeam(
      game.home_team,
      game.away_team,
      game.sport
    );
    
    for (const user of users) {
      // Check if notification already sent for this game
      const existingNotification = await db.notifications.findOne({
        user_id: user.id,
        type: 'favorite_team_reminder',
        'data.game_id': game.id
      });
      
      if (existingNotification) continue;
      
      // Check user's notification settings
      const settings = await db.notification_settings.findByUserId(user.id);
      if (!settings.favorite_team_reminder_enabled) continue;
      
      // Schedule notification job
      await favoriteTeamReminderQueue.add({
        user_id: user.id,
        game_id: game.id,
        game: game,
        reminder_time: new Date(game.game_start_time.getTime() - 3 * 60 * 60 * 1000)
      }, {
        delay: game.game_start_time.getTime() - now.getTime() - 3 * 60 * 60 * 1000
      });
    }
  }
});

// Process reminder jobs
favoriteTeamReminderQueue.process(async (job) => {
  const { user_id, game_id, game } = job.data;
  
  const user = await db.users.findById(user_id);
  const favoriteTeam = user.favorite_teams.find(
    t => (t.team_name === game.home_team || t.team_name === game.away_team) 
      && t.sport === game.sport
  );
  
  // Create notification
  const notification = await db.notifications.create({
    user_id: user_id,
    type: 'favorite_team_reminder',
    title: `${favoriteTeam.team_name} plays in 3 hours!`,
    body: `${game.away_team} @ ${game.home_team} • ${formatGameTime(game.game_start_time)}`,
    data: {
      game_id: game_id,
      sport: game.sport,
      home_team: game.home_team,
      away_team: game.away_team,
      game_start_time: game.game_start_time
    }
  });
  
  // Send push notification
  await fcmService.send({
    token: user.fcm_token,
    notification: {
      title: notification.title,
      body: notification.body
    },
    data: {
      type: 'favorite_team_reminder',
      game_id: game_id
    }
  });
  
  // WebSocket notification
  await websocketService.emitToUser(user_id, 'notification', {
    id: notification.id,
    type: notification.type,
    title: notification.title,
    body: notification.body,
    data: notification.data
  });
});
```

**Game Schedule Data Source:**
- **Option 1:** Integrate with sports data API (The Odds API, SportsDataIO, or ESPN API)
- **Option 2:** Manual entry/admin panel for game schedules
- **Option 3:** Web scraping (not recommended for production)

**Recommended:** The Odds API or SportsDataIO for reliable, structured game data

### Notification Settings Schema

```sql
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
```

---

## V. Phased Development Roadmap

### Phase 1: MVP (Minimum Viable Product)
**Timeline: 8-10 weeks**

#### Week 1-2: Project Setup & Infrastructure
- [ ] Initialize React Native project with Expo
- [ ] Set up backend (Node.js/Express/TypeScript)
- [ ] Configure PostgreSQL database
- [ ] Set up Redis instance
- [ ] Configure CI/CD pipeline
- [ ] Set up development/staging/production environments
- [ ] Implement basic authentication (JWT)

#### Week 3-4: User Onboarding & Profile
- [ ] Design and implement onboarding flow
- [ ] User registration with email verification
- [ ] Age verification integration (Jumio/Onfido)
- [ ] User profile creation with betting unit size setup
- [ ] Favorite teams selection
- [ ] Privacy settings
- [ ] Profile page UI
- [ ] User authentication endpoints

**Deliverables:**
- Complete user registration flow
- Age verification working
- User profile management

#### Week 5-6: Manual Post Creation
- [ ] Post creation UI (manual entry)
- [ ] Leg builder component
- [ ] Odds calculator
- [ ] Unit conversion display
- [ ] Game start time picker
- [ ] Post creation API endpoint
- [ ] Post validation logic (leaderboard eligibility)
- [ ] Post listing/feed API
- [ ] Basic post display in feed

**Deliverables:**
- Users can create posts manually
- Unit conversion working correctly
- Leaderboard eligibility logic implemented

#### Week 7-8: Basic Friends Feed
- [ ] Friend request system
- [ ] Friendship management API
- [ ] Friend search functionality
- [ ] Feed API (posts from friends)
- [ ] Feed UI with infinite scroll
- [ ] Post status display (pending/won/lost)
- [ ] Basic engagement (likes)

**Deliverables:**
- Users can add friends
- Feed shows friends' posts
- Basic social interaction

### Phase 2: Core Features & Advanced Functionality
**Timeline: 10-12 weeks**

#### Week 9-10: Detailed Stats System
- [ ] User stats calculation engine
- [ ] Stats recalculation on post status updates
- [ ] Sport-specific stats tracking
- [ ] Streak calculation logic
- [ ] Stats display on profile page
- [ ] Stats API endpoints

**Deliverables:**
- Accurate user statistics
- Real-time stats updates

#### Week 11-13: Leaderboard Implementation
- [ ] Redis sorted sets setup for leaderboards
- [ ] Leaderboard calculation logic
- [ ] Weekly/monthly/season leaderboard APIs
- [ ] Leaderboard UI with filters
- [ ] Real-time leaderboard updates
- [ ] Leaderboard caching strategy

**Deliverables:**
- Functional leaderboards
- Real-time ranking updates

#### Week 14-16: AI Entry Integration
- [ ] Image upload functionality
- [ ] Cloud storage setup (S3/Cloud Storage)
- [ ] AI/OCR service integration (Google Vision + OpenAI)
- [ ] Bet slip extraction logic
- [ ] Extraction validation
- [ ] AI Entry UI flow
- [ ] User confirmation/edit flow
- [ ] Error handling for failed extractions

**Deliverables:**
- AI Entry feature working
- Accurate bet slip extraction
- User-friendly confirmation flow

#### Week 17-20: Backend Notifications
- [ ] Firebase Cloud Messaging setup
- [ ] Push notification service
- [ ] WebSocket implementation for real-time notifications
- [ ] Friend post notification system
- [ ] Game schedule integration
- [ ] Favorite team reminder scheduler
- [ ] Notification settings management
- [ ] Notification history
- [ ] In-app notification center

**Deliverables:**
- Push notifications working
- Real-time in-app notifications
- Scheduled reminders functional

### Phase 3: Advanced Features & Polish
**Timeline: 6-8 weeks**

#### Week 21-22: Stud/Banned List Feature
- [ ] Stud list functionality (favorite users)
- [ ] Banned/blocked users feature
- [ ] Feed filtering based on lists
- [ ] UI for managing lists
- [ ] API endpoints for list management

**Deliverables:**
- Users can manage stud/banned lists
- Feed respects user preferences

#### Week 23-24: Advanced Explore Feed Logic
- [ ] Algorithm for feed ranking (engagement, recency, relevance)
- [ ] Explore feed (discover new users/posts)
- [ ] Sport-based feed filtering
- [ ] Trending posts algorithm
- [ ] Advanced search functionality

**Deliverables:**
- Intelligent feed algorithm
- Enhanced discovery features

#### Week 25-26: Comments & Enhanced Engagement
- [ ] Comment system
- [ ] Reply to comments
- [ ] Comment notifications
- [ ] Share functionality
- [ ] Post reactions (beyond likes)

**Deliverables:**
- Full engagement features
- Rich social interactions

#### Week 27-28: Testing & Polish
- [ ] Comprehensive testing (unit, integration, E2E)
- [ ] Performance optimization
- [ ] Security audit
- [ ] Bug fixes
- [ ] UI/UX polish
- [ ] Accessibility improvements
- [ ] Documentation
- [ ] App store preparation

**Deliverables:**
- Production-ready application
- Complete documentation

### Post-Launch: Continuous Improvement
- User feedback integration
- Analytics and monitoring
- Performance optimization
- Feature enhancements
- Marketing integration
- Compliance updates

---

## Additional Technical Considerations

### Security
- **Authentication:** JWT tokens with refresh token rotation
- **Authorization:** Role-based access control (RBAC)
- **Data Encryption:** Encrypt sensitive data at rest and in transit
- **API Security:** Rate limiting, input validation, SQL injection prevention
- **Age Verification:** Secure storage and handling of ID documents
- **Compliance:** GDPR, CCPA compliance for user data

### Scalability
- **Database:** Read replicas, connection pooling, query optimization
- **Caching:** Redis caching strategy for frequently accessed data
- **CDN:** CloudFront/Cloudflare for static assets and images
- **Load Balancing:** Horizontal scaling with load balancers
- **Microservices:** Consider breaking into microservices as scale grows

### Monitoring & Analytics
- **Application Monitoring:** New Relic, Datadog, or Sentry
- **Error Tracking:** Sentry for error monitoring
- **Analytics:** Mixpanel or Amplitude for user behavior
- **Logging:** Centralized logging (ELK stack or CloudWatch)
- **Performance:** APM tools for performance monitoring

### Testing Strategy
- **Unit Tests:** Jest for backend, React Native Testing Library for frontend
- **Integration Tests:** API endpoint testing
- **E2E Tests:** Detox or Appium for mobile E2E testing
- **Load Testing:** k6 or Artillery for API load testing

---

## Conclusion

This technical development plan provides a comprehensive roadmap for building the Parlay Pals social betting platform. The architecture is designed to be scalable, maintainable, and compliant with legal requirements while delivering an engaging user experience.

Key highlights:
- **Modern tech stack** optimized for social media applications
- **Unit-based system** maintaining platform's social media status
- **Real-time features** for leaderboards and notifications
- **AI-powered** bet slip extraction for user convenience
- **Phased approach** ensuring MVP delivery and iterative improvement

The plan can be adjusted based on team size, budget, and specific requirements, but provides a solid foundation for development.

