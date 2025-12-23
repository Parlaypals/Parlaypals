# Parlay Pals - Technical Development Documentation

Welcome to the Parlay Pals technical development documentation. This repository contains the complete technical plan, database schemas, API documentation, and project structure for building the Parlay Pals social betting platform.

## 📋 Overview

Parlay Pals is a **social media platform** (not a gambling service) that allows users to share and track bets they've placed elsewhere. The platform uses **Units** instead of monetary values for all performance tracking and leaderboards.

## 📚 Documentation Index

### 1. [Technical Development Plan](./TECHNICAL_DEVELOPMENT_PLAN.md)
The comprehensive technical development plan covering:
- **Tech Stack Recommendations**: Mobile framework, backend, databases, AI/OCR services
- **Core Feature Breakdown**: Detailed architecture for onboarding, posts, stats, leaderboards, and AI entry
- **Data Modeling**: Complete database schemas and relationships
- **UI Mapping**: Screen-to-endpoint mappings for all core features
- **Notifications Strategy**: Real-time and scheduled notification systems
- **Phased Development Roadmap**: 28-week development plan broken into 3 phases

### 2. [Database Schema](./database_schema.sql)
Complete PostgreSQL database schema including:
- User authentication and profiles
- Posts and betting legs
- User statistics and leaderboards
- Social features (friendships, stud/banned lists)
- Engagement (likes, comments)
- AI entry extractions
- Notifications and settings
- Game schedules

### 3. [API Endpoints Reference](./API_ENDPOINTS.md)
Comprehensive API documentation with:
- All REST endpoints with request/response examples
- Authentication endpoints
- User management
- Post creation and management
- Feed and leaderboard endpoints
- Friend management
- AI entry workflow
- Engagement features
- Notifications
- WebSocket events

### 4. [Project Structure](./PROJECT_STRUCTURE.md)
Recommended project organization including:
- Mobile app structure (React Native)
- Backend structure (Node.js/Express)
- Shared code organization
- Infrastructure setup
- Development workflow
- Deployment guidelines

## 🚀 Quick Start

### Prerequisites
- Node.js 18+
- PostgreSQL 15+
- Redis 7+
- React Native development environment (Expo CLI)
- AWS account (for S3, FCM)
- API keys for OpenAI and Google Cloud Vision

### Getting Started

1. **Clone the repository**
   ```bash
   git clone <repository-url>
   cd Parlaypals
   ```

2. **Set up the database**
   ```bash
   psql -U postgres -c "CREATE DATABASE parlaypals;"
   psql -U postgres -d parlaypals -f database_schema.sql
   ```

3. **Set up backend**
   ```bash
   cd backend
   npm install
   cp .env.example .env
   # Edit .env with your configuration
   npm run dev
   ```

4. **Set up mobile app**
   ```bash
   cd mobile
   npm install
   cp .env.example .env
   # Edit .env with your configuration
   npx expo start
   ```

## 🏗️ Architecture Overview

### Tech Stack
- **Mobile**: React Native with Expo
- **Backend**: Node.js with Express.js and TypeScript
- **Primary Database**: PostgreSQL 15+
- **Cache/Leaderboards**: Redis 7+
- **AI/OCR**: Google Cloud Vision API + OpenAI GPT-4 Vision
- **Push Notifications**: Firebase Cloud Messaging
- **Real-time**: WebSocket (Socket.io)

### Key Features
1. **Unit-Based System**: All tracking uses Units, not monetary values
2. **Real-Time Leaderboards**: Redis Sorted Sets for efficient ranking
3. **AI Entry**: Automated bet slip extraction from images
4. **Social Features**: Friends, feed, engagement
5. **Smart Notifications**: Real-time and scheduled notifications

## 📊 Development Phases

### Phase 1: MVP (8-10 weeks)
- User onboarding and age verification
- Manual post creation with unit conversion
- Basic friends feed
- User profiles

### Phase 2: Core Features (10-12 weeks)
- Detailed stats system
- Leaderboard implementation
- AI Entry integration
- Backend notifications

### Phase 3: Advanced Features (6-8 weeks)
- Stud/Banned lists
- Advanced explore feed
- Comments and enhanced engagement
- Testing and polish

## 🔐 Security & Compliance

- **Age Verification**: Multi-tier system with ID verification services
- **Data Encryption**: At rest and in transit
- **Authentication**: JWT with refresh tokens
- **Rate Limiting**: API protection
- **Compliance**: GDPR, CCPA compliant data handling

## 📝 Key Business Rules

1. **Unit Conversion**: `wager_amount_units = wager_amount_currency / user.betting_unit_size`
2. **Leaderboard Eligibility**: Posts must be created before `game_start_time`
3. **Stats Tracking**: All stats calculated in Units only
4. **Post Status**: Updates trigger automatic stats recalculation

## 🤝 Contributing

This is a technical planning document. For development:
1. Follow the phased roadmap
2. Implement features according to the API specifications
3. Use the database schema as the source of truth
4. Follow the project structure guidelines

## 📞 Support

For questions about the technical plan:
- Review the [Technical Development Plan](./TECHNICAL_DEVELOPMENT_PLAN.md)
- Check the [API Endpoints Reference](./API_ENDPOINTS.md)
- Consult the [Database Schema](./database_schema.sql)

## 📄 License

[Specify your license here]

---

## 🚀 Implementation Status

### ✅ Completed (Phase 1 MVP - Partial)

**Backend:**
- ✅ Project structure and configuration
- ✅ Database connection (PostgreSQL)
- ✅ Redis connection
- ✅ Authentication system (JWT, register, login)
- ✅ User repository with unit conversion
- ✅ Post creation with automatic unit calculation
- ✅ Post repository and feed system
- ✅ API endpoints for posts and feed
- ✅ Error handling and validation

**Mobile:**
- ✅ Project structure (React Native/Expo)
- ✅ Redux store setup
- ✅ API client with token management
- ✅ Authentication screens (Login/Register)
- ✅ Navigation (Auth/Main)
- ✅ Feed screen
- ✅ Profile screen
- ✅ Basic UI components

### 🚧 In Progress / Next Steps

- [ ] Complete Create Post screen UI
- [ ] Implement stats calculation service
- [ ] Implement leaderboard system
- [ ] Add friend system
- [ ] Add AI Entry feature
- [ ] Add notifications
- [ ] Add comments and likes
- [ ] Testing and polish

See [SETUP_GUIDE.md](./SETUP_GUIDE.md) for setup instructions.

---

**Note**: This documentation is a living document and should be updated as the project evolves. All schemas, endpoints, and structures are recommendations and can be adjusted based on specific requirements and constraints.

