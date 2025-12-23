# Parlay Pals - Setup Guide

This guide will help you set up the Parlay Pals development environment.

## Prerequisites

- **Node.js** 18+ and npm
- **PostgreSQL** 15+
- **Redis** 7+
- **Expo CLI** (for mobile development)
- **Git**

## Quick Start

### 1. Clone and Install

```bash
# Backend
cd backend
npm install

# Mobile
cd ../mobile
npm install
```

### 2. Database Setup

```bash
# Create database
psql -U postgres -c "CREATE DATABASE parlaypals;"

# Run schema
psql -U postgres -d parlaypals -f database_schema.sql
```

### 3. Environment Configuration

**Backend** (`backend/.env`):
```env
PORT=3000
NODE_ENV=development
DATABASE_URL=postgresql://postgres:password@localhost:5432/parlaypals
REDIS_URL=redis://localhost:6379
JWT_SECRET=your-secret-key-change-in-production
JWT_REFRESH_SECRET=your-refresh-secret-change-in-production
```

**Mobile** (`mobile/.env`):
```env
EXPO_PUBLIC_API_BASE_URL=http://localhost:3000/api/v1
EXPO_PUBLIC_WS_URL=ws://localhost:3000
```

### 4. Start Services

**Terminal 1 - Redis:**
```bash
redis-server
```

**Terminal 2 - Backend:**
```bash
cd backend
npm run dev
```

**Terminal 3 - Mobile:**
```bash
cd mobile
npm start
```

## Testing the Setup

### Backend Health Check
```bash
curl http://localhost:3000/health
```

### Register a User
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

### Login
```bash
curl -X POST http://localhost:3000/api/v1/auth/login \
  -H "Content-Type: application/json" \
  -d '{
    "email": "test@example.com",
    "password": "password123"
  }'
```

## Development Workflow

1. **Backend Changes**: The server auto-reloads with `npm run dev`
2. **Mobile Changes**: Expo hot-reloads automatically
3. **Database Changes**: Update schema and run migrations

## Common Issues

### Database Connection Error
- Ensure PostgreSQL is running: `pg_isready`
- Check DATABASE_URL in `.env`
- Verify database exists: `psql -U postgres -l`

### Redis Connection Error
- Ensure Redis is running: `redis-cli ping`
- Check REDIS_URL in `.env`

### Mobile App Can't Connect to Backend
- Ensure backend is running on port 3000
- Check EXPO_PUBLIC_API_BASE_URL in mobile `.env`
- For physical device, use your computer's IP address instead of localhost

## Next Steps

1. Complete the database schema setup
2. Test authentication flow
3. Create your first post
4. Explore the feed

For detailed API documentation, see [API_ENDPOINTS.md](./API_ENDPOINTS.md)

