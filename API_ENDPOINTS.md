# Parlay Pals API Endpoints Reference

Base URL: `https://api.parlaypals.com/api/v1`

All endpoints require authentication unless otherwise specified. Authentication is done via JWT Bearer token in the Authorization header.

---

## Authentication

### Register User
```
POST /auth/register
Content-Type: application/json

Request:
{
  "username": "string (3-50 chars)",
  "email": "string (valid email)",
  "password": "string (min 8 chars)",
  "betting_unit_size": number (required, > 0)
}

Response: 201
{
  "user": {
    "id": "uuid",
    "username": "string",
    "email": "string",
    "betting_unit_size": number
  },
  "token": "jwt_token",
  "refresh_token": "refresh_token"
}
```

### Login
```
POST /auth/login
Content-Type: application/json

Request:
{
  "email": "string",
  "password": "string"
}

Response: 200
{
  "user": { /* User object */ },
  "token": "jwt_token",
  "refresh_token": "refresh_token"
}
```

### Verify Age
```
POST /auth/verify-age
Content-Type: multipart/form-data

Request:
- id_image: File (JPEG/PNG)
- user_id: UUID

Response: 202
{
  "verification_id": "uuid",
  "status": "processing",
  "message": "Verification in progress"
}
```

### Refresh Token
```
POST /auth/refresh
Content-Type: application/json

Request:
{
  "refresh_token": "string"
}

Response: 200
{
  "token": "new_jwt_token",
  "refresh_token": "new_refresh_token"
}
```

---

## Users

### Get User Profile
```
GET /users/:user_id/profile

Response: 200
{
  "user": {
    "id": "uuid",
    "username": "string",
    "bio": "string",
    "profile_picture_url": "string",
    "privacy_setting": "public" | "private" | "friends_only",
    "favorite_teams": [...],
    "created_at": "ISO 8601"
  },
  "stats": {
    "net_units_pl": number,
    "roi_percentage": number,
    "hit_accuracy_percentage": number,
    "longest_win_streak": number,
    "current_streak": number,
    "current_streak_type": "win" | "loss",
    "total_posts": number,
    "sport_stats": { /* Sport-specific stats */ }
  },
  "friendship_status": "friends" | "none" | "pending" | "blocked",
  "friends_count": number
}
```

### Update Profile
```
PUT /users/:user_id/profile
Content-Type: application/json

Request:
{
  "bio": "string",
  "profile_picture_url": "string",
  "favorite_teams": [...],
  "privacy_setting": "public" | "private" | "friends_only"
}

Response: 200
{
  "user": { /* Updated user object */ }
}
```

### Search Users
```
GET /users/search?query=string&limit=20

Response: 200
{
  "users": [
    {
      "id": "uuid",
      "username": "string",
      "profile_picture_url": "string",
      "bio": "string",
      "mutual_friends_count": number,
      "friendship_status": "none" | "pending_outgoing" | "pending_incoming" | "friends" | "blocked"
    }
  ]
}
```

---

## Posts

### Create Post
```
POST /posts
Content-Type: application/json

Request:
{
  "user_id": "uuid",
  "wager_amount_currency": number,
  "legs": [
    {
      "player_or_team_name": "string",
      "bet_type": "ML" | "O/U_Yards" | "Anytime_TD" | "Spread" | "Total",
      "leg_odds": number (>= 1.0),
      "bet_value": number (optional, for O/U and Spread)
    }
  ],
  "game_start_time": "ISO 8601",
  "sport": "string",
  "description": "string (optional)",
  "call_your_shot_badge": "string (optional)"
}

Response: 201
{
  "post": {
    "id": "uuid",
    "user_id": "uuid",
    "wager_amount_units": number,
    "total_odds": number,
    "potential_payout_units": number,
    "is_leaderboard_eligible": boolean,
    "status": "pending",
    "legs": [...],
    "created_at": "ISO 8601"
  }
}
```

### Get Post
```
GET /posts/:post_id

Response: 200
{
  "post": { /* Full post object with user, legs, engagement */ }
}
```

### Update Post
```
PUT /posts/:post_id
Content-Type: application/json

Request:
{
  "description": "string",
  "call_your_shot_badge": "string"
}

Response: 200
{
  "post": { /* Updated post object */ }
}
Note: Only allowed if status is 'pending' and before game_start_time
```

### Delete Post
```
DELETE /posts/:post_id

Response: 204
Note: Only allowed if status is 'pending'
```

### Update Post Status
```
PUT /posts/:post_id/status
Content-Type: application/json

Request:
{
  "status": "won" | "lost" | "void" | "push",
  "actual_payout_units": number (required if status = 'won')
}

Response: 200
{
  "post": { /* Updated post object */ },
  "stats_updated": true
}
```

### Get User Posts
```
GET /users/:user_id/posts?page=1&limit=20&status=all&sport=string

Response: 200
{
  "posts": [ /* Post objects */ ],
  "pagination": {
    "page": number,
    "limit": number,
    "total": number,
    "has_more": boolean
  }
}
```

---

## Feed

### Get Feed
```
GET /feed?page=1&limit=20&sport=string&status=all&time_range=all

Response: 200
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
      "status": "pending" | "won" | "lost",
      "total_odds": number,
      "wager_amount_units": number,
      "potential_payout_units": number,
      "description": "string",
      "call_your_shot_badge": "string",
      "sport": "string",
      "legs": [...],
      "engagement": {
        "likes_count": number,
        "comments_count": number,
        "shares_count": number,
        "user_liked": boolean
      }
    }
  ],
  "pagination": { /* Pagination object */ }
}
```

---

## Leaderboard

### Get Leaderboard
```
GET /leaderboard?type=units_won&period=weekly&sport=string&limit=100&offset=0

Query Parameters:
- type: 'units_won' | 'longest_odds' | 'roi' | 'hit_accuracy' (required)
- period: 'weekly' | 'monthly' | 'season' | 'all_time' (required)
- sport: string (optional, for season leaderboards)
- limit: number (default: 100)
- offset: number (default: 0)

Response: 200
{
  "leaderboard": [
    {
      "rank": number,
      "user": {
        "id": "uuid",
        "username": "string",
        "profile_picture_url": "string"
      },
      "score": number, // Units won, odds, ROI %, or accuracy %
      "stats": {
        "total_posts": number,
        "wins": number,
        "losses": number
      }
    }
  ],
  "period": "weekly",
  "type": "units_won",
  "updated_at": "ISO 8601"
}
```

---

## Friends

### Send Friend Request
```
POST /friends/request
Content-Type: application/json

Request:
{
  "user_id": "uuid",
  "target_user_id": "uuid"
}

Response: 201
{
  "friendship": {
    "id": "uuid",
    "requester_id": "uuid",
    "addressee_id": "uuid",
    "status": "pending"
  }
}
```

### Accept Friend Request
```
POST /friends/accept
Content-Type: application/json

Request:
{
  "user_id": "uuid",
  "request_id": "uuid"
}

Response: 200
{
  "friendship": {
    "id": "uuid",
    "status": "accepted"
  }
}
```

### Reject/Unfriend
```
DELETE /friends/:friendship_id

Response: 204
```

### Get Friend Requests
```
GET /friends/requests?type=incoming|outgoing

Response: 200
{
  "requests": [
    {
      "id": "uuid",
      "user": { /* User object */ },
      "status": "pending",
      "created_at": "ISO 8601"
    }
  ]
}
```

### Get Friend Suggestions
```
GET /friends/suggestions?limit=10

Response: 200
{
  "suggestions": [
    {
      "user": { /* User object */ },
      "reason": "mutual_friends" | "same_teams" | "location"
    }
  ]
}
```

### Get Friends List
```
GET /users/:user_id/friends?limit=50&offset=0

Response: 200
{
  "friends": [ /* User objects */ ],
  "pagination": { /* Pagination object */ }
}
```

---

## AI Entry

### Upload Bet Slip Image
```
POST /posts/ai-entry/upload
Content-Type: multipart/form-data

Request:
- image: File (JPEG/PNG, max 10MB)
- user_id: UUID

Response: 200
{
  "upload_id": "uuid",
  "image_url": "https://s3.../bet-slip-123.jpg",
  "status": "processing"
}
```

### Process Bet Slip
```
POST /posts/ai-entry/process
Content-Type: application/json

Request:
{
  "upload_id": "uuid",
  "image_url": "string"
}

Response: 202
{
  "extraction_id": "uuid",
  "status": "processing",
  "estimated_completion": "ISO 8601"
}
```

### Get Extraction Results
```
GET /posts/ai-entry/results/:extraction_id

Response: 200
{
  "extraction_id": "uuid",
  "status": "completed" | "processing" | "failed",
  "extracted_data": {
    "wager_amount": number,
    "total_odds": number,
    "legs": [
      {
        "player_or_team_name": "string",
        "bet_type": "string",
        "leg_odds": number,
        "bet_value": number (optional)
      }
    ],
    "sport": "string",
    "game_start_time": "ISO 8601"
  },
  "confidence_scores": {
    "wager_amount": number (0-1),
    "total_odds": number (0-1),
    "legs": [number, ...]
  },
  "requires_review": boolean
}
```

### Confirm and Create Post from AI Entry
```
POST /posts/ai-entry/confirm
Content-Type: application/json

Request:
{
  "extraction_id": "uuid",
  "user_id": "uuid",
  "confirmed_data": {
    "wager_amount": number,
    "legs": [...],
    "description": "string",
    "call_your_shot_badge": "string"
  }
}

Response: 201
{
  "post": { /* Post object */ },
  "message": "Post created successfully"
}
```

---

## Engagement

### Like Post
```
POST /posts/:post_id/like

Response: 201
{
  "like": {
    "id": "uuid",
    "post_id": "uuid",
    "user_id": "uuid"
  },
  "likes_count": number
}
```

### Unlike Post
```
DELETE /posts/:post_id/like

Response: 204
```

### Comment on Post
```
POST /posts/:post_id/comments
Content-Type: application/json

Request:
{
  "content": "string",
  "parent_comment_id": "uuid" (optional, for replies)
}

Response: 201
{
  "comment": {
    "id": "uuid",
    "post_id": "uuid",
    "user_id": "uuid",
    "content": "string",
    "created_at": "ISO 8601"
  }
}
```

### Get Post Comments
```
GET /posts/:post_id/comments?page=1&limit=20

Response: 200
{
  "comments": [ /* Comment objects with nested replies */ ],
  "pagination": { /* Pagination object */ }
}
```

### Update Comment
```
PUT /comments/:comment_id
Content-Type: application/json

Request:
{
  "content": "string"
}

Response: 200
{
  "comment": { /* Updated comment object */ }
}
```

### Delete Comment
```
DELETE /comments/:comment_id

Response: 204
```

---

## Notifications

### Get Notifications
```
GET /notifications?page=1&limit=20&unread_only=false

Response: 200
{
  "notifications": [
    {
      "id": "uuid",
      "type": "friend_post" | "favorite_team_reminder" | "post_result" | "friend_request",
      "title": "string",
      "body": "string",
      "data": { /* Additional payload */ },
      "read": boolean,
      "created_at": "ISO 8601"
    }
  ],
  "pagination": { /* Pagination object */ },
  "unread_count": number
}
```

### Mark Notification as Read
```
POST /notifications/mark-read
Content-Type: application/json

Request:
{
  "notification_id": "uuid" | ["uuid", "uuid", ...]
}

Response: 200
{
  "updated_count": number
}
```

### Mark All Notifications as Read
```
POST /notifications/mark-all-read

Response: 200
{
  "updated_count": number
}
```

### Get Notification Settings
```
GET /notifications/settings

Response: 200
{
  "settings": {
    "friend_post_enabled": boolean,
    "favorite_team_reminder_enabled": boolean,
    "post_result_enabled": boolean,
    "friend_request_enabled": boolean,
    "comment_on_post_enabled": boolean,
    "like_on_post_enabled": boolean,
    "push_notifications_enabled": boolean,
    "email_notifications_enabled": boolean
  }
}
```

### Update Notification Settings
```
PUT /notifications/settings
Content-Type: application/json

Request:
{
  "friend_post_enabled": boolean,
  "favorite_team_reminder_enabled": boolean,
  // ... other settings
}

Response: 200
{
  "settings": { /* Updated settings object */ }
}
```

---

## Stud/Banned Lists

### Add to Stud List
```
POST /users/stud-list
Content-Type: application/json

Request:
{
  "user_id": "uuid",
  "target_user_id": "uuid"
}

Response: 201
{
  "message": "User added to stud list"
}
```

### Remove from Stud List
```
DELETE /users/stud-list/:target_user_id

Response: 204
```

### Get Stud List
```
GET /users/:user_id/stud-list?limit=50

Response: 200
{
  "studs": [ /* User objects */ ]
}
```

### Add to Banned List
```
POST /users/banned-list
Content-Type: application/json

Request:
{
  "user_id": "uuid",
  "target_user_id": "uuid"
}

Response: 201
{
  "message": "User added to banned list"
}
```

### Remove from Banned List
```
DELETE /users/banned-list/:target_user_id

Response: 204
```

---

## Error Responses

All endpoints may return the following error responses:

### 400 Bad Request
```
{
  "error": "validation_error",
  "message": "Invalid input data",
  "details": [
    {
      "field": "username",
      "message": "Username must be between 3 and 50 characters"
    }
  ]
}
```

### 401 Unauthorized
```
{
  "error": "unauthorized",
  "message": "Invalid or expired token"
}
```

### 403 Forbidden
```
{
  "error": "forbidden",
  "message": "You do not have permission to perform this action"
}
```

### 404 Not Found
```
{
  "error": "not_found",
  "message": "Resource not found"
}
```

### 429 Too Many Requests
```
{
  "error": "rate_limit_exceeded",
  "message": "Too many requests. Please try again later.",
  "retry_after": 60
}
```

### 500 Internal Server Error
```
{
  "error": "internal_server_error",
  "message": "An unexpected error occurred"
}
```

---

## WebSocket Events

### Connection
```
ws://api.parlaypals.com/ws?token=jwt_token
```

### Events

#### Client → Server
- `subscribe:feed` - Subscribe to feed updates
- `subscribe:notifications` - Subscribe to notifications
- `subscribe:leaderboard` - Subscribe to leaderboard updates
- `unsubscribe:feed` - Unsubscribe from feed updates

#### Server → Client
- `new_post` - New post from friend
  ```json
  {
    "event": "new_post",
    "data": { /* Post object */ }
  }
  ```
- `post_status_update` - Post status changed
  ```json
  {
    "event": "post_status_update",
    "data": {
      "post_id": "uuid",
      "status": "won" | "lost",
      "actual_payout_units": number
    }
  }
  ```
- `notification` - New notification
  ```json
  {
    "event": "notification",
    "data": { /* Notification object */ }
  }
  ```
- `leaderboard_update` - Leaderboard position changed
  ```json
  {
    "event": "leaderboard_update",
    "data": {
      "type": "units_won",
      "period": "weekly",
      "rank": number
    }
  }
  ```

