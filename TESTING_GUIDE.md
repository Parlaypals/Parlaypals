# Parlay Pals - Testing Guide

## 🧪 Quick Test Checklist

### 1. Test Database Connection

```bash
cd backend
npm run test-db
```

**Expected:** ✅ Database connection successful!

**If it fails:**
- Install PostgreSQL or use Docker
- Create database: `CREATE DATABASE parlaypals;`
- Run schema: `psql -U postgres -d parlaypals -f ../database_schema.sql`

### 2. Test Backend Server

```bash
cd backend
npm run dev
```

**Expected:** Server running on port 3000

**Test health endpoint:**
```bash
curl http://localhost:3000/health
```

**Expected response:**
```json
{"status":"ok","timestamp":"2024-..."}
```

### 3. Test API Endpoints

#### Register User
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

**Expected:** 201 status with user object and tokens

#### Login
```bash
curl -X POST http://localhost:3000/api/v1/auth/login \
  -H "Content-Type: application/json" \
  -d '{
    "email": "test@example.com",
    "password": "password123"
  }'
```

**Expected:** 200 status with user object and tokens

#### Create Post (requires auth token)
```bash
# Save token from login response
TOKEN="your-jwt-token-here"

curl -X POST http://localhost:3000/api/v1/posts \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer $TOKEN" \
  -d '{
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
    "game_start_time": "2024-12-01T18:00:00Z",
    "sport": "NFL",
    "description": "Test parlay"
  }'
```

**Expected:** 201 status with post object

### 4. Test Mobile App

```bash
cd mobile
npm start
```

**Then:**
1. Scan QR code with Expo Go app
2. Test registration flow
3. Test login flow
4. Test creating a post
5. Test viewing feed

## 📋 Full Test Suite

### Backend API Tests

Create `backend/tests/api.test.js`:

```javascript
const axios = require('axios');

const BASE_URL = 'http://localhost:3000/api/v1';

async function runTests() {
  let token = '';
  let userId = '';
  let postId = '';

  try {
    // Test 1: Register
    console.log('Test 1: User Registration...');
    const registerRes = await axios.post(`${BASE_URL}/auth/register`, {
      username: 'testuser',
      email: 'test@example.com',
      password: 'password123',
      betting_unit_size: 10.00,
    });
    token = registerRes.data.token;
    userId = registerRes.data.user.id;
    console.log('✅ Registration successful');

    // Test 2: Login
    console.log('Test 2: User Login...');
    const loginRes = await axios.post(`${BASE_URL}/auth/login`, {
      email: 'test@example.com',
      password: 'password123',
    });
    console.log('✅ Login successful');

    // Test 3: Create Post
    console.log('Test 3: Create Post...');
    const postRes = await axios.post(
      `${BASE_URL}/posts`,
      {
        wager_amount_currency: 25.00,
        legs: [
          {
            player_or_team_name: 'Kansas City Chiefs',
            bet_type: 'ML',
            leg_odds: 1.50,
          },
        ],
        game_start_time: '2024-12-01T18:00:00Z',
        sport: 'NFL',
      },
      {
        headers: { Authorization: `Bearer ${token}` },
      }
    );
    postId = postRes.data.post.id;
    console.log('✅ Post created');

    // Test 4: Get Feed
    console.log('Test 4: Get Feed...');
    await axios.get(`${BASE_URL}/feed`, {
      headers: { Authorization: `Bearer ${token}` },
    });
    console.log('✅ Feed retrieved');

    // Test 5: Get Leaderboard
    console.log('Test 5: Get Leaderboard...');
    await axios.get(`${BASE_URL}/leaderboard?type=units_won&period=weekly`);
    console.log('✅ Leaderboard retrieved');

    console.log('\n🎉 All tests passed!');
  } catch (error) {
    console.error('❌ Test failed:', error.response?.data || error.message);
    process.exit(1);
  }
}

runTests();
```

## 🔍 Manual Testing Checklist

### Authentication
- [ ] Register new user
- [ ] Login with credentials
- [ ] Refresh token works
- [ ] Invalid credentials rejected

### Posts
- [ ] Create post with multiple legs
- [ ] Unit conversion calculates correctly
- [ ] Post appears in feed
- [ ] Update post status
- [ ] Stats recalculate on status update

### Friends
- [ ] Search for users
- [ ] Send friend request
- [ ] Accept friend request
- [ ] Reject friend request
- [ ] View friends list
- [ ] Unfriend user

### Leaderboard
- [ ] View weekly leaderboard
- [ ] View monthly leaderboard
- [ ] Filter by sport
- [ ] Different leaderboard types work

### Engagement
- [ ] Like post
- [ ] Unlike post
- [ ] Create comment
- [ ] Reply to comment
- [ ] View comments

### AI Entry
- [ ] Upload bet slip image
- [ ] Processing completes
- [ ] Extracted data displayed
- [ ] Confirm and create post

## 🐛 Common Issues & Solutions

### Issue: Database Connection Failed
**Solution:**
1. Check PostgreSQL is running
2. Verify DATABASE_URL in .env
3. Ensure database exists
4. Check credentials

### Issue: Redis Connection Failed
**Solution:**
1. Check Redis is running
2. Verify REDIS_URL in .env
3. Test: `redis-cli ping`

### Issue: Port Already in Use
**Solution:**
```bash
# Find process using port 3000
netstat -ano | findstr :3000  # Windows
lsof -i :3000  # Mac/Linux

# Kill process or change PORT in .env
```

### Issue: CORS Errors
**Solution:**
- Update CORS_ORIGIN in .env
- For mobile development, use `*` or your IP address

## 📊 Performance Testing

### Load Test (using Apache Bench)
```bash
# Install ab (Apache Bench)
# Test registration endpoint
ab -n 100 -c 10 -p register.json -T application/json \
  http://localhost:3000/api/v1/auth/register
```

### Database Performance
```sql
-- Check query performance
EXPLAIN ANALYZE SELECT * FROM posts WHERE user_id = '...';

-- Check indexes
SELECT * FROM pg_indexes WHERE tablename = 'posts';
```

## ✅ Pre-Deployment Testing

Before deploying to production:

1. **Run all API tests**
2. **Test with real data**
3. **Load test critical endpoints**
4. **Test error handling**
5. **Verify security (rate limiting, validation)**
6. **Test mobile app on real devices**
7. **Test AI Entry with real bet slips**
8. **Verify notifications work**

