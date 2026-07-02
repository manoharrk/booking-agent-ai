#!/bin/bash
# Code formatting and linting

echo "Formatting code with black..."
cd backend
black app tests

echo "Linting with flake8..."
flake8 app tests --max-line-length=120 --extend-ignore=E203,W503

echo "Type checking with mypy..."
mypy app --ignore-missing-imports

echo "✅ Code quality checks completed!"