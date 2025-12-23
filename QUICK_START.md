# Parlay Pals - Quick Start Guide

## 🚀 Get Running in 5 Minutes

### Option 1: Manual Setup (No Docker)

#### Step 1: Install Dependencies
```bash
# Backend
cd backend
npm install

# Mobile
cd ../mobile
npm install
```

#### Step 2: Set Up Database

**Option A: Use Cloud Database (Easiest)**
- Sign up for free PostgreSQL at [Supabase](https://supabase.com) or [Neon](https://neon.tech)
- Copy connection string to `backend/.env` as `DATABASE_URL`

**Option B: Local PostgreSQL**
```bash
# Install PostgreSQL, then:
psql -U postgres -c "CREATE DATABASE parlaypals;"
psql -U postgres -d parlaypals -f database_schema.sql
```

#### Step 3: Set Up Redis

**Option A: Cloud Redis**
- Use [Redis Cloud](https://redis.com/try-free/) free tier
- Copy connection string to `backend/.env` as `REDIS_URL`

**Option B: Local Redis**
```bash
# Install Redis, then:
redis-server
```

#### Step 4: Configure Environment

Create `backend/.env`:
```env
PORT=3000
DATABASE_URL=postgresql://user:pass@host:5432/parlaypals
REDIS_URL=redis://localhost:6379
JWT_SECRET=your-random-secret-key-here
JWT_REFRESH_SECRET=your-random-refresh-secret-here
```

#### Step 5: Start Backend
```bash
cd backend
npm run dev
```

#### Step 6: Test Backend
```bash
# In another terminal
cd backend
npm run test:api
```

#### Step 7: Start Mobile App
```bash
cd mobile
npm start
# Scan QR code with Expo Go app
```

### Option 2: Docker Setup (Recommended)

#### Prerequisites
- Install [Docker Desktop](https://www.docker.com/products/docker-desktop)

#### Quick Start
```bash
# Start database and Redis
cd backend
docker-compose -f docker-compose.dev.yml up -d

# Wait 10 seconds, then run schema
# (On Windows PowerShell)
.\scripts\setup-docker-db.ps1

# Or manually:
docker exec -i parlaypals-db-dev psql -U postgres -d parlaypals < ../database_schema.sql

# Configure .env
# DATABASE_URL=postgresql://postgres:password@localhost:5432/parlaypals
# REDIS_URL=redis://localhost:6379

# Start backend
npm run dev
```

## ✅ Verify Everything Works

### 1. Test Database
```bash
cd backend
npm run test-db
```

### 2. Test API
```bash
cd backend
npm run test:api
```

### 3. Test Health Endpoint
```bash
curl http://localhost:3000/health
```

### 4. Test Mobile
- Open Expo Go app
- Scan QR code
- Try registering a user

## 🎯 First User Flow

1. **Register** → Create account with betting unit size
2. **Create Post** → Manual entry or AI Entry
3. **View Feed** → See your posts
4. **Add Friends** → Search and send requests
5. **View Leaderboard** → See rankings
6. **Check Profile** → View your stats

## 🔧 Troubleshooting

### "Cannot connect to database"
- Check PostgreSQL is running
- Verify DATABASE_URL in .env
- Test: `psql -U postgres -d parlaypals`

### "Cannot connect to Redis"
- Check Redis is running
- Test: `redis-cli ping`

### "Port 3000 already in use"
- Change PORT in .env
- Or kill process: `netstat -ano | findstr :3000`

### Mobile app can't connect
- Check backend is running
- Update API_BASE_URL in mobile/.env
- For physical device, use your computer's IP instead of localhost

## 📱 Mobile App Configuration

Create `mobile/.env`:
```env
EXPO_PUBLIC_API_BASE_URL=http://localhost:3000/api/v1
EXPO_PUBLIC_WS_URL=ws://localhost:3000
```

For physical device testing:
```env
EXPO_PUBLIC_API_BASE_URL=http://YOUR_COMPUTER_IP:3000/api/v1
EXPO_PUBLIC_WS_URL=ws://YOUR_COMPUTER_IP:3000
```

Find your IP:
- Windows: `ipconfig` → IPv4 Address
- Mac/Linux: `ifconfig` or `ip addr`

## 🎉 You're Ready!

Once everything is running:
- Backend: http://localhost:3000
- Health: http://localhost:3000/health
- Mobile: Scan QR code with Expo Go

See `DEPLOYMENT_GUIDE.md` for production deployment!

