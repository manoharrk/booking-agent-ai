#!/bin/bash
# Stop all services

echo "Stopping Booking Agent AI services..."
docker-compose down
echo "✅ Services stopped successfully!"