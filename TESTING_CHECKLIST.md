# Parlay Pals - Testing Checklist

## ✅ Pre-Deployment Testing

### 1. Database Connection
```bash
cd backend
npm run test-db
```
- [ ] Connection successful
- [ ] Tables created
- [ ] Indexes created

### 2. Server Startup
```bash
cd backend
npm run dev
```
- [ ] Server starts without errors
- [ ] Health endpoint responds: `curl http://localhost:3000/health`
- [ ] No TypeScript errors
- [ ] All routes registered

### 3. Authentication Flow
- [ ] Register new user
- [ ] Login with credentials
- [ ] Get access token
- [ ] Refresh token works
- [ ] Invalid credentials rejected

### 4. Post Creation
- [ ] Create post manually
- [ ] Unit conversion works correctly
- [ ] Leaderboard eligibility checked
- [ ] Post appears in feed
- [ ] Post status can be updated

### 5. AI Entry
- [ ] Upload bet slip image
- [ ] Extraction processes
- [ ] Extracted data displayed
- [ ] Can confirm and create post
- [ ] Error handling works

### 6. Friends System
- [ ] Search for users
- [ ] Send friend request
- [ ] Accept friend request
- [ ] Reject friend request
- [ ] View friends list
- [ ] Unfriend works

### 7. Feed
- [ ] Feed shows friends' posts
- [ ] Pagination works
- [ ] Filters work (sport, status, time)
- [ ] Pull-to-refresh works

### 8. Leaderboard
- [ ] Weekly leaderboard loads
- [ ] Monthly leaderboard loads
- [ ] Type filters work
- [ ] Rankings update correctly

### 9. Engagement
- [ ] Like post
- [ ] Unlike post
- [ ] Create comment
- [ ] Reply to comment
- [ ] Delete comment
- [ ] Engagement counts update

### 10. Profile & Stats
- [ ] View own profile
- [ ] View other user profiles
- [ ] Stats display correctly
- [ ] Stats update on post status change

## 🧪 API Testing Scripts

### Test Registration
```bash
curl -X POST http://localhost:3000/api/v1/auth/register \
  -H "Content-Type: application/json" \
  -d '{
    "username": "testuser",
    "email": "test@example.com",
    "password": "password123",
    "betting_unit_size": 10.00
  }'
```

### Test Login
```bash
curl -X POST http://localhost:3000/api/v1/auth/login \
  -H "Content-Type: application/json" \
  -d '{
    "email": "test@example.com",
    "password": "password123"
  }'
```

### Test Create Post (replace TOKEN)
```bash
curl -X POST http://localhost:3000/api/v1/posts \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer YOUR_TOKEN" \
  -d '{
    "wager_amount_currency": 25.00,
    "legs": [
      {
        "player_or_team_name": "Kansas City Chiefs",
        "bet_type": "ML",
        "leg_odds": 1.50
      }
    ],
    "game_start_time": "2024-12-01T18:00:00Z",
    "sport": "NFL",
    "description": "Test post"
  }'
```

### Test Feed (replace TOKEN)
```bash
curl -X GET http://localhost:3000/api/v1/feed \
  -H "Authorization: Bearer YOUR_TOKEN"
```

## 📱 Mobile App Testing

### Setup
1. Start backend server
2. Update mobile `.env` with correct API URL
3. Start Expo: `cd mobile && npm start`

### Test Flow
- [ ] App launches
- [ ] Can register new account
- [ ] Can login
- [ ] Feed loads
- [ ] Can create post
- [ ] Can view profile
- [ ] Can search for friends
- [ ] Can send friend request
- [ ] Leaderboard displays

## 🐛 Common Issues & Fixes

### Issue: "Cannot connect to database"
**Fix:** 
- Check PostgreSQL is running
- Verify DATABASE_URL in .env
- Check database exists

### Issue: "Redis connection failed"
**Fix:**
- Check Redis is running
- Verify REDIS_URL in .env
- Test: `redis-cli ping`

### Issue: "Port 3000 already in use"
**Fix:**
- Change PORT in .env
- Or kill process using port 3000

### Issue: "Module not found"
**Fix:**
- Run `npm install` in backend directory
- Check node_modules exists

## ✅ Deployment Readiness

Before deploying to production:

- [ ] All tests pass
- [ ] Environment variables configured
- [ ] Database migrations run
- [ ] SSL certificates configured
- [ ] CORS properly configured
- [ ] Rate limiting enabled
- [ ] Error logging set up
- [ ] Monitoring configured
- [ ] Backups configured

