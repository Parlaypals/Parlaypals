# Parlay Pals Project Structure

## Recommended Project Organization

```
parlaypals/
├── mobile/                          # React Native mobile app
│   ├── src/
│   │   ├── screens/
│   │   │   ├── Auth/
│   │   │   │   ├── LoginScreen.tsx
│   │   │   │   ├── RegisterScreen.tsx
│   │   │   │   └── AgeVerificationScreen.tsx
│   │   │   ├── Home/
│   │   │   │   ├── FeedScreen.tsx
│   │   │   │   └── PostDetailScreen.tsx
│   │   │   ├── CreatePost/
│   │   │   │   ├── CreatePostScreen.tsx
│   │   │   │   ├── ManualEntryScreen.tsx
│   │   │   │   ├── AIEntryScreen.tsx
│   │   │   │   └── LegBuilderScreen.tsx
│   │   │   ├── Leaderboard/
│   │   │   │   └── LeaderboardScreen.tsx
│   │   │   ├── Friends/
│   │   │   │   ├── FindFriendsScreen.tsx
│   │   │   │   ├── FriendRequestsScreen.tsx
│   │   │   │   └── FriendsListScreen.tsx
│   │   │   ├── Profile/
│   │   │   │   ├── ProfileScreen.tsx
│   │   │   │   ├── EditProfileScreen.tsx
│   │   │   │   └── UserPostsScreen.tsx
│   │   │   └── Settings/
│   │   │       ├── SettingsScreen.tsx
│   │   │       └── NotificationSettingsScreen.tsx
│   │   ├── components/
│   │   │   ├── common/
│   │   │   │   ├── Button.tsx
│   │   │   │   ├── Input.tsx
│   │   │   │   ├── Card.tsx
│   │   │   │   └── LoadingSpinner.tsx
│   │   │   ├── posts/
│   │   │   │   ├── PostCard.tsx
│   │   │   │   ├── PostLeg.tsx
│   │   │   │   ├── PostStatusBadge.tsx
│   │   │   │   └── EngagementBar.tsx
│   │   │   ├── leaderboard/
│   │   │   │   ├── LeaderboardCard.tsx
│   │   │   │   └── LeaderboardFilter.tsx
│   │   │   └── profile/
│   │   │       ├── StatsCard.tsx
│   │   │       └── SportStatsTab.tsx
│   │   ├── navigation/
│   │   │   ├── AppNavigator.tsx
│   │   │   ├── AuthNavigator.tsx
│   │   │   └── MainNavigator.tsx
│   │   ├── services/
│   │   │   ├── api/
│   │   │   │   ├── client.ts
│   │   │   │   ├── auth.ts
│   │   │   │   ├── posts.ts
│   │   │   │   ├── users.ts
│   │   │   │   ├── leaderboard.ts
│   │   │   │   └── notifications.ts
│   │   │   ├── websocket/
│   │   │   │   └── websocketClient.ts
│   │   │   ├── notifications/
│   │   │   │   └── pushNotifications.ts
│   │   │   └── storage/
│   │   │       └── asyncStorage.ts
│   │   ├── hooks/
│   │   │   ├── useAuth.ts
│   │   │   ├── useFeed.ts
│   │   │   ├── useLeaderboard.ts
│   │   │   └── useNotifications.ts
│   │   ├── utils/
│   │   │   ├── formatters.ts
│   │   │   ├── validators.ts
│   │   │   └── calculations.ts
│   │   ├── store/
│   │   │   ├── authSlice.ts
│   │   │   ├── postsSlice.ts
│   │   │   └── store.ts
│   │   ├── types/
│   │   │   ├── user.ts
│   │   │   ├── post.ts
│   │   │   └── api.ts
│   │   └── constants/
│   │       ├── colors.ts
│   │       ├── sizes.ts
│   │       └── config.ts
│   ├── assets/
│   │   ├── images/
│   │   ├── fonts/
│   │   └── icons/
│   ├── App.tsx
│   ├── app.json
│   └── package.json
│
├── backend/                         # Node.js/Express backend
│   ├── src/
│   │   ├── controllers/
│   │   │   ├── authController.ts
│   │   │   ├── userController.ts
│   │   │   ├── postController.ts
│   │   │   ├── feedController.ts
│   │   │   ├── leaderboardController.ts
│   │   │   ├── friendController.ts
│   │   │   ├── aiEntryController.ts
│   │   │   └── notificationController.ts
│   │   ├── services/
│   │   │   ├── auth/
│   │   │   │   ├── jwtService.ts
│   │   │   │   └── passwordService.ts
│   │   │   ├── posts/
│   │   │   │   ├── postService.ts
│   │   │   │   ├── postCalculationService.ts
│   │   │   │   └── postValidationService.ts
│   │   │   ├── stats/
│   │   │   │   ├── statsCalculationService.ts
│   │   │   │   └── statsUpdateService.ts
│   │   │   ├── leaderboard/
│   │   │   │   ├── leaderboardService.ts
│   │   │   │   └── redisLeaderboardService.ts
│   │   │   ├── ai/
│   │   │   │   ├── betSlipExtractor.ts
│   │   │   │   ├── visionService.ts
│   │   │   │   └── extractionValidator.ts
│   │   │   ├── notifications/
│   │   │   │   ├── notificationService.ts
│   │   │   │   ├── pushNotificationService.ts
│   │   │   │   └── scheduledNotificationService.ts
│   │   │   └── ageVerification/
│   │   │       └── ageVerificationService.ts
│   │   ├── models/
│   │   │   ├── User.ts
│   │   │   ├── Post.ts
│   │   │   ├── PostLeg.ts
│   │   │   ├── UserStats.ts
│   │   │   ├── Friendship.ts
│   │   │   └── Notification.ts
│   │   ├── repositories/
│   │   │   ├── userRepository.ts
│   │   │   ├── postRepository.ts
│   │   │   ├── statsRepository.ts
│   │   │   ├── friendRepository.ts
│   │   │   └── notificationRepository.ts
│   │   ├── middleware/
│   │   │   ├── authMiddleware.ts
│   │   │   ├── validationMiddleware.ts
│   │   │   ├── errorHandler.ts
│   │   │   └── rateLimiter.ts
│   │   ├── routes/
│   │   │   ├── authRoutes.ts
│   │   │   ├── userRoutes.ts
│   │   │   ├── postRoutes.ts
│   │   │   ├── feedRoutes.ts
│   │   │   ├── leaderboardRoutes.ts
│   │   │   ├── friendRoutes.ts
│   │   │   ├── aiEntryRoutes.ts
│   │   │   └── notificationRoutes.ts
│   │   ├── jobs/
│   │   │   ├── statsRecalculationJob.ts
│   │   │   ├── leaderboardUpdateJob.ts
│   │   │   ├── favoriteTeamReminderJob.ts
│   │   │   └── gameScheduleSyncJob.ts
│   │   ├── websocket/
│   │   │   ├── websocketServer.ts
│   │   │   └── websocketHandlers.ts
│   │   ├── utils/
│   │   │   ├── logger.ts
│   │   │   ├── errors.ts
│   │   │   ├── validators.ts
│   │   │   └── formatters.ts
│   │   ├── config/
│   │   │   ├── database.ts
│   │   │   ├── redis.ts
│   │   │   ├── aws.ts
│   │   │   └── environment.ts
│   │   ├── types/
│   │   │   ├── express.d.ts
│   │   │   └── models.ts
│   │   └── app.ts
│   ├── tests/
│   │   ├── unit/
│   │   ├── integration/
│   │   └── e2e/
│   ├── migrations/
│   │   └── *.sql
│   ├── seeds/
│   │   └── seedData.ts
│   ├── server.ts
│   ├── tsconfig.json
│   └── package.json
│
├── shared/                          # Shared types and utilities
│   ├── types/
│   │   ├── user.ts
│   │   ├── post.ts
│   │   ├── api.ts
│   │   └── enums.ts
│   └── utils/
│       └── validators.ts
│
├── infrastructure/                  # Infrastructure as Code
│   ├── docker/
│   │   ├── Dockerfile.backend
│   │   ├── Dockerfile.mobile
│   │   └── docker-compose.yml
│   ├── kubernetes/                  # Optional: K8s configs
│   ├── terraform/                   # Optional: Infrastructure provisioning
│   └── scripts/
│       ├── deploy.sh
│       └── migrate.sh
│
├── docs/                            # Documentation
│   ├── TECHNICAL_DEVELOPMENT_PLAN.md
│   ├── API_ENDPOINTS.md
│   ├── database_schema.sql
│   ├── PROJECT_STRUCTURE.md
│   └── DEPLOYMENT.md
│
├── .github/
│   └── workflows/
│       ├── ci.yml
│       └── cd.yml
│
├── .env.example
├── .gitignore
└── README.md
```

## Key Directories Explained

### Mobile (`mobile/`)
- **screens/**: All screen components organized by feature
- **components/**: Reusable UI components
- **services/**: API clients, WebSocket, and external service integrations
- **hooks/**: Custom React hooks for data fetching and state management
- **store/**: Redux or Zustand state management
- **types/**: TypeScript type definitions

### Backend (`backend/`)
- **controllers/**: Request handlers, input validation, response formatting
- **services/**: Business logic layer
- **models/**: Database models/entities
- **repositories/**: Data access layer (database queries)
- **middleware/**: Express middleware (auth, validation, error handling)
- **routes/**: API route definitions
- **jobs/**: Background jobs (cron, queues)
- **websocket/**: WebSocket server and handlers

### Shared (`shared/`)
- Shared TypeScript types between frontend and backend
- Common validation utilities
- Shared constants and enums

## Technology-Specific Files

### Mobile Dependencies (package.json)
```json
{
  "dependencies": {
    "react-native": "^0.72.0",
    "expo": "~49.0.0",
    "@react-navigation/native": "^6.1.0",
    "@reduxjs/toolkit": "^1.9.0",
    "react-redux": "^8.1.0",
    "axios": "^1.5.0",
    "socket.io-client": "^4.6.0",
    "expo-notifications": "~0.20.0",
    "expo-image-picker": "~14.3.0",
    "react-native-reanimated": "~3.3.0"
  }
}
```

### Backend Dependencies (package.json)
```json
{
  "dependencies": {
    "express": "^4.18.0",
    "typescript": "^5.2.0",
    "pg": "^8.11.0",
    "redis": "^4.6.0",
    "socket.io": "^4.6.0",
    "jsonwebtoken": "^9.0.0",
    "bcrypt": "^5.1.0",
    "bull": "^4.11.0",
    "openai": "^4.0.0",
    "@google-cloud/vision": "^3.2.0",
    "aws-sdk": "^2.1500.0",
    "firebase-admin": "^11.10.0",
    "joi": "^17.11.0",
    "winston": "^3.10.0"
  }
}
```

## Environment Variables

### Backend (.env)
```env
# Server
PORT=3000
NODE_ENV=development

# Database
DATABASE_URL=postgresql://user:password@localhost:5432/parlaypals
DB_POOL_MIN=2
DB_POOL_MAX=10

# Redis
REDIS_URL=redis://localhost:6379

# JWT
JWT_SECRET=your-secret-key
JWT_EXPIRES_IN=24h
JWT_REFRESH_SECRET=your-refresh-secret
JWT_REFRESH_EXPIRES_IN=7d

# AWS S3
AWS_ACCESS_KEY_ID=your-access-key
AWS_SECRET_ACCESS_KEY=your-secret-key
AWS_REGION=us-east-1
S3_BUCKET_NAME=parlaypals-uploads

# AI Services
OPENAI_API_KEY=your-openai-key
GOOGLE_CLOUD_VISION_API_KEY=your-google-key

# Firebase (Push Notifications)
FIREBASE_PROJECT_ID=your-project-id
FIREBASE_PRIVATE_KEY=your-private-key
FIREBASE_CLIENT_EMAIL=your-client-email

# Age Verification
JUMIO_API_TOKEN=your-jumio-token
JUMIO_API_SECRET=your-jumio-secret

# Sports Data API
SPORTS_DATA_API_KEY=your-sports-data-key
```

### Mobile (.env)
```env
API_BASE_URL=https://api.parlaypals.com/api/v1
WS_URL=wss://api.parlaypals.com/ws
```

## Development Workflow

### Local Development Setup

1. **Database Setup**
   ```bash
   cd backend
   psql -U postgres -c "CREATE DATABASE parlaypals;"
   psql -U postgres -d parlaypals -f ../docs/database_schema.sql
   ```

2. **Backend Setup**
   ```bash
   cd backend
   npm install
   cp .env.example .env
   # Edit .env with your configuration
   npm run dev
   ```

3. **Mobile Setup**
   ```bash
   cd mobile
   npm install
   cp .env.example .env
   # Edit .env with your configuration
   npx expo start
   ```

4. **Redis Setup**
   ```bash
   redis-server
   ```

### Testing

```bash
# Backend tests
cd backend
npm run test              # Unit tests
npm run test:integration  # Integration tests
npm run test:e2e         # E2E tests

# Mobile tests
cd mobile
npm run test             # Unit tests
npm run test:e2e         # E2E tests (Detox)
```

### Code Quality

```bash
# Linting
npm run lint

# Type checking
npm run type-check

# Formatting
npm run format
```

## Deployment Structure

### Production Environment
- **Backend**: Deployed on AWS ECS, Google Cloud Run, or similar
- **Database**: AWS RDS PostgreSQL (Multi-AZ for high availability)
- **Redis**: AWS ElastiCache or Redis Cloud
- **CDN**: CloudFront/Cloudflare for static assets
- **Mobile**: App Store (iOS) and Google Play Store (Android)

### CI/CD Pipeline
1. Code pushed to repository
2. GitHub Actions triggers build
3. Run tests and linting
4. Build Docker images
5. Deploy to staging environment
6. Run E2E tests
7. Deploy to production (on approval)

