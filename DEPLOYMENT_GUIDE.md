# Parlay Pals - Deployment Guide

## 🚀 Quick Start with Docker (Recommended)

### Prerequisites
- Docker and Docker Compose installed
- Node.js 18+ (for local development)

### Option 1: Full Docker Deployment

1. **Start all services:**
   ```bash
   docker-compose up -d
   ```

2. **Check services are running:**
   ```bash
   docker-compose ps
   ```

3. **View logs:**
   ```bash
   docker-compose logs -f backend
   ```

4. **Test the API:**
   ```bash
   curl http://localhost:3000/health
   ```

### Option 2: Docker for Database/Redis Only (Development)

1. **Start database and Redis:**
   ```bash
   cd backend
   docker-compose -f docker-compose.dev.yml up -d
   ```

2. **Update backend/.env:**
   ```env
   DATABASE_URL=postgresql://postgres:password@localhost:5432/parlaypals
   REDIS_URL=redis://localhost:6379
   ```

3. **Run backend locally:**
   ```bash
   cd backend
   npm run dev
   ```

## 📋 Manual Setup

### 1. Database Setup

#### Using Docker (Easiest)
```bash
docker run --name parlaypals-db \
  -e POSTGRES_PASSWORD=password \
  -e POSTGRES_DB=parlaypals \
  -p 5432:5432 \
  -v postgres_data:/var/lib/postgresql/data \
  -d postgres:15-alpine

# Wait for database to be ready
sleep 5

# Run schema
psql -h localhost -U postgres -d parlaypals -f database_schema.sql
```

#### Using Local PostgreSQL
```bash
# Create database
psql -U postgres -c "CREATE DATABASE parlaypals;"

# Run schema
psql -U postgres -d parlaypals -f database_schema.sql

# Test connection
cd backend
npm run test-db
```

### 2. Redis Setup

#### Using Docker
```bash
docker run --name parlaypals-redis \
  -p 6379:6379 \
  -v redis_data:/data \
  -d redis:7-alpine
```

#### Using Local Redis
```bash
# Install Redis (varies by OS)
# Windows: Download from https://redis.io/download
# Mac: brew install redis
# Linux: sudo apt-get install redis-server

# Start Redis
redis-server
```

### 3. Backend Setup

```bash
cd backend

# Install dependencies
npm install

# Create .env file
cp .env.example .env

# Edit .env with your configuration
# Required:
# - DATABASE_URL
# - REDIS_URL
# - JWT_SECRET
# - JWT_REFRESH_SECRET

# Test database connection
npm run test-db

# Start development server
npm run dev

# Or build and start production
npm run build
npm start
```

### 4. Mobile App Setup

```bash
cd mobile

# Install dependencies
npm install

# Create .env file
echo "EXPO_PUBLIC_API_BASE_URL=http://localhost:3000/api/v1" > .env
echo "EXPO_PUBLIC_WS_URL=ws://localhost:3000" >> .env

# Start Expo
npm start
```

## 🌐 Production Deployment

### Backend Deployment Options

#### Option 1: Railway
1. Connect GitHub repository
2. Add PostgreSQL service
3. Add Redis service
4. Set environment variables
5. Deploy

#### Option 2: Heroku
```bash
# Install Heroku CLI
heroku create parlaypals-api

# Add PostgreSQL
heroku addons:create heroku-postgresql:hobby-dev

# Add Redis
heroku addons:create heroku-redis:hobby-dev

# Set environment variables
heroku config:set JWT_SECRET=your-secret
heroku config:set JWT_REFRESH_SECRET=your-refresh-secret
# ... other env vars

# Deploy
git push heroku main
```

#### Option 3: AWS/DigitalOcean
- Use Docker Compose on a VPS
- Or use managed services (RDS, ElastiCache)
- Deploy backend as container or Node.js app

### Environment Variables for Production

```env
NODE_ENV=production
PORT=3000

# Database
DATABASE_URL=postgresql://user:pass@host:5432/parlaypals

# Redis
REDIS_URL=redis://host:6379

# JWT
JWT_SECRET=your-super-secret-key-min-32-chars
JWT_REFRESH_SECRET=your-super-secret-refresh-key-min-32-chars
JWT_EXPIRES_IN=24h
JWT_REFRESH_EXPIRES_IN=7d

# AWS S3 (for AI Entry images)
AWS_ACCESS_KEY_ID=your-key
AWS_SECRET_ACCESS_KEY=your-secret
AWS_REGION=us-east-1
S3_BUCKET_NAME=parlaypals-uploads

# AI Services
OPENAI_API_KEY=your-openai-key
GOOGLE_CLOUD_VISION_API_KEY=your-google-key

# Firebase (Push Notifications)
FIREBASE_PROJECT_ID=your-project-id
FIREBASE_PRIVATE_KEY=your-private-key
FIREBASE_CLIENT_EMAIL=your-client-email

# CORS
CORS_ORIGIN=https://your-frontend-domain.com
```

### Mobile App Deployment

#### iOS
```bash
cd mobile
eas build --platform ios
eas submit --platform ios
```

#### Android
```bash
cd mobile
eas build --platform android
eas submit --platform android
```

## ✅ Pre-Deployment Checklist

### Backend
- [ ] Database created and schema applied
- [ ] Redis running
- [ ] Environment variables configured
- [ ] JWT secrets set (strong, random)
- [ ] AWS S3 configured (for AI Entry)
- [ ] OpenAI API key set
- [ ] Firebase credentials set (for push notifications)
- [ ] CORS origin configured
- [ ] Server starts without errors
- [ ] Health check endpoint works

### Mobile
- [ ] API base URL configured
- [ ] WebSocket URL configured
- [ ] App builds successfully
- [ ] All screens navigate correctly
- [ ] API calls work

## 🧪 Testing

### Test Backend
```bash
cd backend

# Test database connection
npm run test-db

# Test server starts
npm run dev
# In another terminal:
curl http://localhost:3000/health

# Test registration
curl -X POST http://localhost:3000/api/v1/auth/register \
  -H "Content-Type: application/json" \
  -d '{
    "username": "testuser",
    "email": "test@example.com",
    "password": "password123",
    "betting_unit_size": 10.00
  }'
```

### Test Mobile
```bash
cd mobile
npm start
# Scan QR code with Expo Go app
```

## 📊 Monitoring

### Health Checks
- Backend: `GET /health`
- Database: Check connection
- Redis: Check connection

### Logs
```bash
# Docker logs
docker-compose logs -f backend

# Local logs
# Check console output from npm run dev
```

## 🔒 Security Checklist

- [ ] Strong JWT secrets (32+ characters, random)
- [ ] HTTPS enabled in production
- [ ] CORS properly configured
- [ ] Rate limiting enabled
- [ ] Input validation on all endpoints
- [ ] SQL injection prevention (using parameterized queries)
- [ ] Password hashing (bcrypt)
- [ ] Environment variables not committed to git
- [ ] Database credentials secure
- [ ] API keys stored securely

## 🐛 Troubleshooting

### Database Connection Issues
```bash
# Check if PostgreSQL is running
docker ps  # or check service status

# Test connection manually
psql -h localhost -U postgres -d parlaypals

# Check DATABASE_URL format
# Should be: postgresql://user:password@host:port/database
```

### Redis Connection Issues
```bash
# Check if Redis is running
docker ps
redis-cli ping  # Should return PONG

# Check REDIS_URL format
# Should be: redis://host:port
```

### Backend Won't Start
```bash
# Check for missing dependencies
cd backend
npm install

# Check TypeScript errors
npm run type-check

# Check for missing environment variables
# All required vars should be in .env
```

## 📝 Next Steps After Deployment

1. **Set up monitoring** (e.g., Sentry, LogRocket)
2. **Set up analytics** (e.g., Mixpanel, Amplitude)
3. **Configure CI/CD** (GitHub Actions, etc.)
4. **Set up backups** for database
5. **Configure domain and SSL**
6. **Set up CDN** for static assets
7. **Configure email service** (for email verification)
8. **Set up error tracking**

## 🎯 Production URLs

After deployment, update mobile app `.env`:
```env
EXPO_PUBLIC_API_BASE_URL=https://api.parlaypals.com/api/v1
EXPO_PUBLIC_WS_URL=wss://api.parlaypals.com
```
