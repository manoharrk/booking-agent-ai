# Architecture Overview - Booking Agent AI

## System Architecture

Booking Agent AI follows a **Clean Architecture** with clear separation of concerns, enabling scalability for 100,000+ users and thousands of concurrent monitoring jobs.

```
┌─────────────────────────────────────────────────────────────┐
│                    PRESENTATION LAYER                       │
│  Next.js Frontend │ Flutter Mobile │ Admin Panel │ API Docs │
└─────────────────────────────────────────────────────────────┘
                              │
                    REST API (Versioned)
                              │
┌─────────────────────────────────────────────────────────────┐
│                      API GATEWAY LAYER                       │
│           NGINX (Load Balancing, Rate Limiting)            │
└─────────────────────────────────────────────────────────────┘
                              │
┌─────────────────────────────────────────────────────────────┐
│                   APPLICATION LAYER (FastAPI)              │
│  ┌──────────┐  ┌──────────┐  ┌──────────┐  ┌──────────┐   │
│  │   Auth   │  │  Tasks   │  │ Profiles │  │ Reports  │   │
│  │  Routes  │  │  Routes  │  │  Routes  │  │  Routes  │   │
│  └──────────┘  └──────────┘  └──────────┘  └──────────┘   │
└─────────────────────────────────────────────────────────────┘
                              │
┌─────────────────────────────────────────────────────────────┐
│                   BUSINESS LOGIC LAYER                       │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐      │
│  │ Auth Service │  │ Task Service │  │ Booking Svc  │      │
│  └──────────────┘  └──────────────┘  └──────────────┘      │
└─────────────────────────────────────────────────────────────┘
                              │
┌─────────────────────────────────────────────────────────────┐
│                   PERSISTENCE LAYER                          │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐      │
│  │ PostgreSQL   │  │ Redis Cache  │  │ Message Q    │      │
│  │  Database    │  │  (Sessions)  │  │ (Celery)     │      │
│  └──────────────┘  └──────────────┘  └──────────────┘      │
└─────────────────────────────────────────────────────────────┘
                              │
┌─────────────────────────────────────────────────────────────┐
│                   BACKGROUND WORKERS                         │
│  ┌──────────┐  ┌──────────┐  ┌──────────┐  ┌──────────┐   │
│  │ Monitoring│  │ Notif.   │  │ Analytics│  │ Cleanup  │   │
│  │ Worker   │  │ Worker   │  │ Worker   │  │ Worker   │   │
│  └──────────┘  └──────────┘  └──────────┘  └──────────┘   │
└─────────────────────────────────────────────────────────────┘
                              │
┌─────────────────────────────────────────────────────────────┐
│              EXTERNAL INTEGRATIONS & PLUGINS                │
│  ┌──────────┐  ┌──────────┐  ┌──────────┐  ┌──────────┐   │
│  │Playwright│  │ Website  │  │ Payment  │  │ OAuth    │   │
│  │ Engine   │  │ Connectors│ │ Gateway  │  │ Providers│   │
│  └──────────┘  └──────────┘  └──────────┘  └──────────┘   │
└─────────────────────────────────────────────────────────────┘
```

## Layered Architecture Details

### 1. Presentation Layer
- **Frontend**: Next.js React application with TypeScript
- **Mobile**: Flutter app for iOS/Android
- **Admin Panel**: Dashboard for system management
- **API Documentation**: Auto-generated Swagger/OpenAPI docs

### 2. API Gateway Layer
- **NGINX**: Reverse proxy, load balancing, rate limiting
- **SSL/TLS**: HTTPS encryption
- **Request routing**: To appropriate backend instances

### 3. Application Layer (FastAPI)
```
app/
├── api/
│   ├── v1/
│   │   ├── auth.py         # Authentication endpoints
│   │   ├── users.py        # User management
│   │   ├── tasks.py        # Booking tasks
│   │   ├── profiles.py     # Booking profiles
│   │   ├── websites.py     # Website plugins
│   │   └── bookings.py     # Booking operations
│   └── v2/                 # Future API versions
├── core/
│   ├── config.py           # Configuration management
│   ├── security.py         # JWT, OAuth, password hashing
│   └── constants.py        # App constants
├── models/                 # SQLAlchemy models
├── schemas/                # Pydantic schemas
├── services/               # Business logic
├── dependencies/           # Dependency injection
└── main.py                 # FastAPI app initialization
```

### 4. Business Logic Layer (Services)
- **UserService**: User registration, authentication, profile management
- **TaskService**: Create, update, delete, retrieve booking tasks
- **BookingService**: Handle booking operations
- **MonitoringService**: Coordinate monitoring workflows
- **NotificationService**: Send notifications via email, push, SMS
- **PluginService**: Manage website connectors

### 5. Persistence Layer
- **PostgreSQL**: Primary database (users, tasks, bookings, audit logs)
- **Redis**: Session cache, rate limiting, temporary data
- **Celery Message Queue**: Task distribution to workers

### 6. Background Workers (Celery)
- **Monitoring Worker**: Runs booking task schedulers
- **Notification Worker**: Sends notifications asynchronously
- **Analytics Worker**: Aggregates usage statistics
- **Cleanup Worker**: Database maintenance, old record archival

### 7. External Integrations
- **Playwright**: Browser automation engine
- **Website Connectors**: Plugin system for each website
- **Payment Gateway**: Process payments (Stripe, Razorpay, etc.)
- **OAuth Providers**: Google, GitHub authentication
- **Email Service**: SendGrid, AWS SES
- **SMS/Push**: Twilio, Firebase Cloud Messaging

## Data Flow

### Booking Task Creation Flow
```
User (Frontend)
    ↓
  POST /api/v1/tasks
    ↓
FastAPI Route Handler
    ↓
Validate with Pydantic Schema
    ↓
TaskService.create_task()
    ↓
Save to PostgreSQL
    ↓
Publish to Celery Queue
    ↓
Monitoring Worker picks up task
    ↓
Load Website Plugin
    ↓
Start Playwright Browser
    ↓
Execute monitoring logic
```

### Booking Availability Detection Flow
```
Monitoring Worker (Running Task)
    ↓
Every X seconds:
    ↓
Check availability via Plugin
    ↓
If Available:
    ↓
  Fill Form with Saved Profile
      ↓
  Submit Booking
      ↓
  Publish Success Event
        ↓
  Notify User
        ↓
  Save Booking Record
        ↓
  Update Task Status
    ↓
If CAPTCHA:
    ↓
  Pause Task
    ↓
  Notify User
    ↓
  Wait for User Input
    ↓
  Resume
    ↓
If Error:
    ↓
  Implement Retry Strategy
    ↓
  Update Error Log
    ↓
  Notify User if Critical
```

## Scalability Design

### Horizontal Scaling
- **Stateless API servers**: Multiple FastAPI instances behind NGINX load balancer
- **Database connection pooling**: PgBouncer for PostgreSQL
- **Celery worker pool**: Multiple worker instances consuming from Redis queue
- **Redis cluster**: Sentinel or Cluster mode for high availability

### Database Optimization
- **Indexes**: On frequently queried columns (user_id, task_id, status)
- **Partitioning**: Tables partitioned by date for logs and monitoring data
- **Read replicas**: For analytics and reporting workloads
- **Query optimization**: EXPLAIN ANALYZE for slow queries

### Caching Strategy
- **User sessions**: Redis cache (TTL: 24 hours)
- **Website plugins**: In-memory cache (TTL: 1 hour)
- **Rate limits**: Redis counters
- **API responses**: CDN for static content (frontend)

### Monitoring & Observability
- **Prometheus**: Metrics collection
- **Grafana**: Visualization and alerting
- **ELK Stack**: Logs aggregation and analysis
- **Sentry**: Error tracking and debugging
- **Health checks**: API health endpoint, worker heartbeats

## Security Architecture

### Authentication
- **JWT tokens**: Access tokens (15 min) + Refresh tokens (7 days)
- **OAuth2**: Google, GitHub login integration
- **Multi-factor authentication**: OTP via SMS/Email

### Authorization
- **Role-Based Access Control (RBAC)**:
  - Admin: Full system access
  - Manager: Team and task management
  - User: Own tasks and bookings
  - Guest: Read-only access

### Data Protection
- **Password hashing**: bcrypt with salt
- **Credential encryption**: AES-256 at rest
- **API authentication**: JWT bearer tokens
- **CSRF protection**: CSRF tokens for state-changing operations
- **XSS protection**: Content Security Policy headers
- **SQL injection**: SQLAlchemy ORM parameterized queries

### Audit & Compliance
- **Audit logging**: All user actions logged
- **Activity tracking**: Login, modification, deletion events
- **GDPR compliance**: Data export, anonymization, deletion
- **Rate limiting**: 100 requests/minute per user

## Deployment Architecture

### Development
- Docker Compose: Local multi-container setup
- Hot reload: Uvicorn development server
- Database: PostgreSQL in container
- Message queue: Redis in container

### Production
- **Kubernetes**: Orchestration
  - FastAPI deployment (3+ replicas)
  - Celery workers (scaled based on queue depth)
  - PostgreSQL StatefulSet
  - Redis deployment

- **Infrastructure as Code**: Terraform
  - AWS/Azure/GCP resources
  - VPC, security groups, load balancers
  - Auto-scaling groups
  - Database backups

- **Monitoring**:
  - Prometheus scraping metrics
  - Grafana dashboards
  - ELK for centralized logging
  - Sentry for error tracking

## Technology Choices Rationale

| Component | Choice | Reason |
|-----------|--------|--------|
| Backend Framework | FastAPI | High performance, async support, auto documentation |
| ORM | SQLAlchemy | Flexible, powerful, widely adopted |
| Job Queue | Celery + Redis | Distributed task processing, scalable |
| Browser Automation | Playwright | Cross-platform, fast, good API |
| Frontend Framework | Next.js | SSR, SEO, excellent DX |
| Mobile | Flutter | Cross-platform, high performance |
| Database | PostgreSQL | ACID compliance, extensible, reliable |
| Cache | Redis | Fast, in-memory, supports various data types |
| Containerization | Docker | Reproducible, portable, efficient |
| Orchestration | Kubernetes | Industry standard, auto-scaling, self-healing |
| Monitoring | Prometheus | Time-series metrics, powerful querying |

## Next Steps

See [DATABASE.md](./DATABASE.md) for database schema design and [API.md](./API.md) for REST API specifications.