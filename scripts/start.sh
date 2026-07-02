#!/bin/bash
# Start all services with Docker Compose

set -e

echo "Starting Booking Agent AI services..."

# Check if .env file exists
if [ ! -f .env ]; then
    echo "Creating .env file from template..."
    cp backend/.env.example .env
fi

# Build and start services
docker-compose up -d

echo ""
echo "✅ Services started successfully!"
echo ""
echo "Services are running at:"
echo "  - Backend API: http://localhost:8000"
echo "  - API Documentation: http://localhost:8000/docs"
echo "  - PostgreSQL: localhost:5432"
echo "  - Redis: localhost:6379"
echo ""
echo "View logs with: docker-compose logs -f"
echo "Stop services with: docker-compose down"