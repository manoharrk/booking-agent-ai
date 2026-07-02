#!/bin/bash
# Run tests

set -e

echo "Running tests..."
cd backend
pytest tests/ -v --cov=app --cov-report=html
echo "✅ Tests completed! Coverage report available in htmlcov/index.html"