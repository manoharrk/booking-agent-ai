#!/bin/bash
# Initialize database schema

set -e

echo "Running database migrations..."
cd backend
alembic upgrade head
echo "Database migrations completed!"

echo "Creating default roles and permissions..."
python -m scripts.init_db
echo "Default data created!"

echo "Setup complete!"