# BALR Soccer Academy

A production-grade, full-stack soccer training platform built as a monorepo. The system enables players to follow structured training drills with video guidance, track their progress over time, and receive personalized training plans — while giving administrators full control through a dedicated dashboard.

## System Design

### High-Level Architecture

```
                                  ┌─────────────────────┐
                                  │    CloudFront CDN    │
                                  │  (Video Delivery)    │
                                  └──────────┬──────────┘
                                             │
┌──────────────┐   ┌──────────────┐   ┌──────┴──────────┐   ┌──────────────┐
│  Mobile App  │   │ Admin Panel  │   │    AWS S3        │   │   Firebase   │
│  (Flutter)   │   │  (React)     │   │  (Media Store)   │   │    (FCM)     │
└──────┬───────┘   └──────┬───────┘   └──────────────────┘   └──────┬───────┘
       │                  │                                         │
       │    HTTPS         │    HTTPS                                │
       └──────────┬───────┘                                         │
                  │                                                 │
         ┌────────▼────────┐                                        │
         │   NestJS API    │◄───────────────────────────────────────┘
         │                 │
         │  ┌───────────┐  │   ┌─────────────────┐
         │  │ JWT Auth   │  │   │                 │
         │  │ Guards     │  │   │   PostgreSQL    │
         │  │ Rate Limit │  ├──►│   (TypeORM)     │
         │  │ Validation │  │   │                 │
         │  └───────────┘  │   └─────────────────┘
         │                 │
         └─────────────────┘
```

### Data Flow

```
User Action (Mobile/Admin)
    │
    ▼
┌─────────────────────────────────────────────────────────┐
│  API Gateway Layer                                      │
│  ├── Rate Limiting (500 req/5min global, 10/min auth)   │
│  ├── Helmet (Security Headers)                          │
│  ├── CORS Validation                                    │
│  └── Request Validation (class-validator)                │
└─────────────────────┬───────────────────────────────────┘
                      │
                      ▼
┌─────────────────────────────────────────────────────────┐
│  Authentication Layer                                   │
│  ├── JWT Bearer Token Verification                      │
│  ├── Session Validation (per-request)                   │
│  ├── Role-Based Access Control (USER / SUPER_ADMIN)     │
│  └── Device Fingerprinting (IP, UA, OS, Browser)        │
└─────────────────────┬───────────────────────────────────┘
                      │
                      ▼
┌─────────────────────────────────────────────────────────┐
│  Business Logic Layer (11 Modules)                      │
│  ├── AuthenticationModule    ├── TrainingPlansModule     │
│  ├── AdminModule             ├── SessionPlansModule      │
│  ├── DrillsModule            ├── NotificationsModule     │
│  ├── UserProfileModule       ├── AppRatingModule         │
│  ├── UserProgressModule      ├── ImprovesModule          │
│  └── SeederModule                                       │
└─────────────────────┬───────────────────────────────────┘
                      │
                      ▼
┌─────────────────────────────────────────────────────────┐
│  Data Layer                                             │
│  ├── PostgreSQL (21 entities, TypeORM)                  │
│  ├── AWS S3 (media storage + multipart upload)          │
│  ├── Firebase FCM (push notifications)                  │
│  └── SMTP (transactional email)                         │
└─────────────────────────────────────────────────────────┘
```

### Database Schema (21 Entities)

```
┌─────────────────┐     ┌─────────────────┐     ┌─────────────────┐
│      User       │     │   UserSession   │     │  UserActivity   │
│─────────────────│     │─────────────────│     │─────────────────│
│ uuid (PK)       │◄──┐ │ uuid (PK)       │     │ uuid (PK)       │
│ email           │   ├─│ userId (FK)     │     │ userId (FK)     │
│ password        │   │ │ refreshToken    │     │ activityType    │
│ fullName        │   │ │ ipAddress       │     │ metadata (JSON) │
│ role            │   │ │ deviceType      │     │ ipAddress       │
│ isActive        │   │ │ isLoggedOut     │     └─────────────────┘
│ profilePicture  │   │ └─────────────────┘
│ position        │   │
│ level/points    │   │  ┌─────────────────┐     ┌─────────────────┐
└─────────────────┘   │  │  UserProgress   │     │  DrillSession   │
                      │  │─────────────────│     │─────────────────│
                      ├─►│ userId (FK)     │     │ userId (FK)     │
                      │  │ totalPoints     │     │ drillId (FK)    │
                      │  │ currentLevel    │     │ totalReps       │
                      │  │ currentStreak   │     │ repsCompleted   │
                      │  │ bestStreak      │     │ totalScore      │
                      │  │ drillsCompleted │     │ successRate     │
                      │  └─────────────────┘     │ avgRepTime      │
                      │                          └─────────────────┘
                      │
                      │  ┌─────────────────┐     ┌─────────────────┐
                      │  │  TrainingPlan   │     │ TrainingPlanDay │
                      ├─►│─────────────────│◄───►│─────────────────│
                      │  │ durationDays    │     │ sessionId (FK)  │
                      │  │ daysPerWeek     │     │ date            │
                      │  │ level           │     │ isCompleted     │
                      │  │ status          │     │ dayOrder        │
                      │  └─────────────────┘     └─────────────────┘
                      │
                      │  ┌─────────────────┐     ┌─────────────────┐
                      │  │  DeviceToken    │     │  Notification   │
                      └─►│─────────────────│     │─────────────────│
                         │ token (unique)  │     │ userId (FK)     │
                         │ platform        │     │ title / body    │
                         │ isActive        │     │ scheduledAt     │
                         └─────────────────┘     │ isRead / isSent │
                                                 └─────────────────┘

┌─────────────────┐     ┌─────────────────┐     ┌─────────────────┐
│  DrillCategory  │     │     Drill       │     │   Improves      │
│─────────────────│     │─────────────────│     │─────────────────│
│ uuid (PK)       │◄───►│ categoryId (FK) │     │ uuid (PK)       │
│ title           │     │ title           │     │ name (unique)   │
│ image           │     │ videoUrl (S3)   │     │ icon            │
└─────────────────┘     │ level / reps    │     └─────────────────┘
                        │ drillType       │
                        │ equipment (JSON)│     ┌─────────────────┐
                        └─────────────────┘     │   SessionPlan   │
                                                │─────────────────│
┌─────────────────┐     ┌─────────────────┐     │ name / level    │
│   AppRating     │     │   PlanEvent     │     │ image           │
│─────────────────│     │─────────────────│     └────────┬────────┘
│ userId (FK)     │     │ planId (FK)     │              │
│ rating (1-5)    │     │ title / date    │     ┌────────▼────────┐
│ review          │     │ note / color    │     │  SessionDrill   │
│ platform        │     └─────────────────┘     │─────────────────│
└─────────────────┘                             │ drillId (FK)    │
                                                │ sortOrder       │
                                                └─────────────────┘
```

## Tech Stack

| Layer | Technology | Purpose |
|-------|-----------|---------|
| **Backend** | NestJS, TypeORM, PostgreSQL | REST API, ORM, Data persistence |
| **Mobile** | Flutter, BLoC, Dio | Cross-platform app, State management, HTTP |
| **Admin** | React, Vite, Tailwind, Zustand | Dashboard, Build tool, Styling, State |
| **Auth** | JWT, Argon2, Passport | Token auth, Password hashing, Strategy |
| **Storage** | AWS S3, CloudFront | Media files, CDN delivery |
| **Notifications** | Firebase FCM, Nodemailer | Push notifications, Email |
| **CI/CD** | GitHub Actions | Automated deployment |
| **Infra** | AWS EB, AWS Amplify, PostgreSQL | API hosting, Admin hosting, Database |

## Project Structure

```
balr-academy/
├── apps/
│   ├── api/                    # NestJS Backend
│   │   ├── src/
│   │   │   ├── auth/           # Authentication (JWT, OTP, sessions)
│   │   │   ├── admin/          # Admin user management
│   │   │   ├── drills/         # Drill CRUD + video upload
│   │   │   ├── training-plans/ # Plan generation + calendar
│   │   │   ├── session-plans/  # Session management
│   │   │   ├── user-profile/   # Profile + account deletion
│   │   │   ├── user-progress/  # Progress tracking + levels
│   │   │   ├── notifications/  # FCM + motivation engine
│   │   │   ├── app-rating/     # App ratings + stats
│   │   │   ├── improves/       # Skill improvement tags
│   │   │   ├── s3/             # S3 + multipart upload
│   │   │   ├── config/         # App + JWT configuration
│   │   │   ├── guards/         # JWT + Role guards
│   │   │   └── interceptors/   # Logging + Response
│   │   └── libs/common/        # Shared entities, DTOs, modules
│   │
│   ├── mobile/                 # Flutter Mobile App
│   │   └── lib/
│   │       ├── features/
│   │       │   ├── auth/       # Sign in, sign up, OTP
│   │       │   ├── home/       # Drills, plans, sessions
│   │       │   ├── profile/    # User profile management
│   │       │   ├── notifications/
│   │       │   └── user_progress/
│   │       ├── core/           # Theme, widgets, utils
│   │       └── services/       # API, auth, notifications
│   │
│   └── admin/                  # React Admin Panel
│       └── src/
│           ├── pages/          # 12 admin pages
│           ├── components/     # Layout, ProtectedRoute
│           └── lib/            # API client, CDN helpers
│
├── .github/workflows/          # CI/CD pipelines
│   ├── deploy-api.yml          # API → Elastic Beanstalk
│   ├── deploy-admin.yml        # Admin → Amplify
│   └── test.yml                # PR test runner
│
└── docs/                       # Deployment documentation
```

## Key Features

### Player Experience (Mobile)
- **Drill Library** — Browse categorized drills with video demonstrations
- **Drill Execution** — Timer-based, rep-based, and goal-based drill types with audio cues and haptic feedback
- **Training Plans** — Auto-generated plans (30/45/60 days) based on skill level and schedule
- **Calendar View** — Track training days, mark completions, add custom events
- **Progress Tracking** — Points, levels (2000pts/level), streaks, success rates, and drill history
- **Session Plans** — Curated drill sequences for structured workouts
- **Push Notifications** — Training reminders, event alerts, and motivational messages

### Admin Dashboard (Web)
- **User Management** — View users, activity logs, session history, CSV export
- **Content Management** — Create/edit drill categories, drills with video upload, session plans
- **Training Plan Oversight** — View all active plans and user progress
- **Notification Center** — Send manual notifications, manage motivation content, view delivery logs
- **Analytics** — Dashboard stats, app ratings, user activity tracking
- **Drag-and-Drop** — Reorder drills within categories

### API (74 Endpoints)
- **Authentication** — Signup, login, OTP verification, password reset, multi-session management
- **RBAC** — Role-based access control (User / Super Admin)
- **Media** — S3 video upload with multipart support for large files, CloudFront CDN delivery
- **Notifications** — Firebase FCM push, SMTP email, cron-based scheduling, motivation engine
- **Security** — Rate limiting, Helmet headers, input validation, device fingerprinting

## Security

| Feature | Implementation |
|---------|---------------|
| Password Hashing | Argon2 (primary) + bcrypt fallback |
| Authentication | JWT access tokens + refresh token rotation |
| Session Management | Per-device sessions with fingerprinting (IP, UA, OS) |
| OTP Verification | 6-digit codes, 10-min expiry, failed attempt tracking |
| Rate Limiting | Global (500/5min) + Auth endpoints (10/1min) |
| Input Validation | class-validator with whitelist mode |
| File Validation | MIME type + magic bytes verification |
| Security Headers | Helmet (XSS, HSTS, content-type sniffing) |
| Account Deletion | 30-day grace period with OTP confirmation |
| Activity Logging | All user actions tracked with metadata |

## Getting Started

### Prerequisites

- Node.js >= 18.0.0
- PostgreSQL >= 14.0
- Flutter >= 3.7.2

### Installation

```bash
# Clone the repository
git clone https://github.com/farisaljohari/balr-academy.git
cd balr-academy

# Install all dependencies
npm run install:all
```

### Environment Setup

Copy the example environment files and fill in your values:

```bash
cp apps/api/.env.example apps/api/.env
cp apps/admin/.env.example apps/admin/.env
cp apps/mobile/.env.example apps/mobile/.env
```

### Running Locally

```bash
# Start everything (API + Mobile)
npm run dev

# Or individually
npm run dev:api       # API at http://localhost:3000
npm run dev:admin     # Admin at http://localhost:5173
npm run dev:mobile    # Flutter device selector
```

### Database

```bash
# Create the database
createdb balr_db

# Seed the super admin account
npm run seed:admin
```

### API Documentation

Swagger UI is available at `http://localhost:3000/api` when the API is running.

## Deployment

The project includes full CI/CD with GitHub Actions:

| Service | Platform | Trigger |
|---------|----------|---------|
| API | AWS Elastic Beanstalk | Push to `main` (apps/api changes) |
| Admin | AWS Amplify | Push to `main` (apps/admin changes) |
| Mobile | Manual | `flutter build apk` / `flutter build ios` |

Detailed deployment guides are in the [docs/](docs/) folder:

- [GitHub CI/CD Setup](docs/GITHUB-CICD-SETUP.md)
- [Troubleshooting](docs/TROUBLESHOOTING.md)

## API Endpoints Overview

| Module | Prefix | Endpoints | Auth |
|--------|--------|-----------|------|
| Authentication | `/v1/authentication` | 12 | Public + JWT |
| Admin | `/v1/admin` | 16 | Super Admin |
| Drills | `/drills` | 14 | JWT + Admin |
| Training Plans | `/v1/training-plans` | 18 | JWT |
| Session Plans | `/v1/session-plans` | 8 | JWT + Admin |
| User Profile | `/user/profile` | 11 | JWT |
| User Progress | `/user-progress` | 4 | JWT |
| Notifications | `/notifications` | 6 | JWT |
| Admin Notifications | `/notifications/admin` | 14 | Super Admin |
| Improves | `/improves` | 6 | JWT + Admin |
| App Rating | `/app/rate`, `/admin/ratings` | 4 | JWT + Admin |

## License

MIT — see [LICENSE](LICENSE) for details.

## Author

**Faris Al Johari**
