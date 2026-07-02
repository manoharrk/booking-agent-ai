# Booking Agent AI

An enterprise-grade SaaS platform that monitors booking availability and automates the booking workflow across multiple websites while respecting security measures and terms of service.

## 🎯 Overview

Booking Agent AI helps users automate repetitive booking tasks across various platforms including:
- Trek Booking
- Event Booking
- Bus Booking
- Flight Booking
- Railway Monitoring
- Visa Appointment Monitoring
- Passport Appointment Monitoring
- Hotel Booking
- Government Portal Booking
- Theme Park Booking

## 🏗️ Tech Stack

### Backend
- **Python 3.13** with **FastAPI**
- **SQLAlchemy** ORM with **Alembic** migrations
- **Celery** + **Redis** for background jobs
- **Playwright** + **BeautifulSoup** for web automation
- **PostgreSQL** for persistent storage
- **JWT Authentication** with OAuth2 support
- **Pydantic** for data validation

### Frontend
- **Next.js** with React & TypeScript
- **TailwindCSS** + **Shadcn UI** components
- **TanStack Query** for data fetching
- **React Hook Form** + **Zod** for forms
- **Recharts** for analytics

### Mobile
- **Flutter** with **Riverpod** state management
- **Firebase Push Notifications**
- Biometric authentication support

### Infrastructure
- **Docker** & **Docker Compose**
- **NGINX** reverse proxy
- **GitHub Actions** CI/CD
- **Kubernetes**, **Terraform** ready
- **Prometheus** + **Grafana** monitoring
- **ELK Stack** for logging
- **Sentry** for error tracking

## 📁 Project Structure

```
booking-agent-ai/
├── backend/                    # Python FastAPI backend
│   ├── app/
│   │   ├── api/               # REST API endpoints
│   │   ├── core/              # Config, security, constants
│   │   ├── models/            # SQLAlchemy ORM models
│   │   ├── schemas/           # Pydantic request/response models
│   │   ├── services/          # Business logic layer
│   │   ├── dependencies/      # FastAPI dependency injection
│   │   └── main.py            # FastAPI app factory
│   ├── migrations/            # Alembic database migrations
│   ├── tests/                 # Test suite
│   ├── requirements.txt
│   ├── Dockerfile
│   └── .env.example
├── frontend/                   # Next.js React frontend
│   ├── app/
│   ├── components/
│   ├── lib/
│   ├── pages/
│   ├── styles/
│   └── package.json
├── mobile/                     # Flutter mobile app
│   ├── lib/
│   ├── android/
│   ├── ios/
│   └── pubspec.yaml
├── docker/                     # Docker configurations
│   ├── docker-compose.yml
│   ├── Dockerfile.backend
│   └── Dockerfile.frontend
├── infrastructure/             # Terraform, K8s manifests
│   ├── terraform/
│   └── k8s/
├── docs/                       # Documentation
│   ├── ARCHITECTURE.md
│   ├── DATABASE.md
│   ├── API.md
│   └── DEPLOYMENT.md
├── scripts/                    # Utility scripts
├── plugins/                    # Website connector plugins
└── .github/                    # GitHub Actions workflows
```

## 🚀 Quick Start

### Prerequisites
- Docker & Docker Compose
- Python 3.13+
- Node.js 18+
- Git

### Development Setup

```bash
# Clone the repository
git clone https://github.com/manoharrk/booking-agent-ai.git
cd booking-agent-ai

# Start services with Docker Compose
docker-compose up -d

# Backend API: http://localhost:8000
# Frontend: http://localhost:3000
# PostgreSQL: localhost:5432
# Redis: localhost:6379
```

### Backend Development

```bash
# Create virtual environment
python -m venv venv
source venv/bin/activate  # On Windows: venv\Scripts\activate

# Install dependencies
pip install -r backend/requirements.txt

# Run migrations
alembic upgrade head

# Start development server
uvicorn app.main:app --reload
```

### Frontend Development

```bash
cd frontend
npm install
npm run dev
```

## 📚 Documentation

- [Architecture Overview](./docs/ARCHITECTURE.md)
- [Database Schema](./docs/DATABASE.md)
- [API Documentation](./docs/API.md)
- [Deployment Guide](./docs/DEPLOYMENT.md)
- [Plugin Development](./docs/PLUGIN_DEVELOPMENT.md)

## 🔐 Security

- Encrypted credential storage
- JWT-based authentication
- Role-Based Access Control (RBAC)
- Rate limiting & CSRF protection
- XSS & SQL injection protection
- HTTPS enforced in production
- Secure secrets management

## 📊 Key Features

### Phase 1 (Current)
- ✅ User authentication & authorization
- ✅ Database architecture
- ✅ Docker setup
- ✅ API scaffolding

### Phase 2 (Upcoming)
- Backend APIs for users, tasks, profiles
- Booking task management

### Phase 3+
- Frontend UI
- Playwright engine
- Plugin system
- Monitoring scheduler
- Notification system

## 🤝 Contributing

See [CONTRIBUTING.md](./CONTRIBUTING.md) for guidelines.

## 📄 License

MIT License - see [LICENSE](./LICENSE) file for details

## 📧 Support

For issues and questions, please open a GitHub issue or contact support@bookingagentai.com

---

**Built with ❤️ by the Booking Agent AI Team**