# Contributing to Booking Agent AI

Thank you for your interest in contributing to Booking Agent AI! This document provides guidelines and instructions for contributing.

## Code of Conduct

Please be respectful and constructive in all interactions.

## Getting Started

### Prerequisites
- Python 3.13+
- Node.js 18+
- Docker & Docker Compose
- Git

### Setup Development Environment

```bash
# Clone repository
git clone https://github.com/manoharrk/booking-agent-ai.git
cd booking-agent-ai

# Create feature branch
git checkout -b feature/your-feature-name

# Follow development setup in README.md
```

## Development Workflow

1. **Create a feature branch** from `main`
2. **Write code** following project conventions
3. **Write tests** for your changes (>90% coverage)
4. **Run linting & formatting**
5. **Commit with clear messages**
6. **Push and create a Pull Request**

## Code Standards

### Backend (Python)
- Follow **PEP 8** style guide
- Use **type hints** for all functions
- Write **docstrings** for modules, classes, and functions
- Use **SOLID principles** and **Clean Architecture**
- Add comments for complex logic

```python
def create_user(email: str, password: str) -> User:
    """
    Create a new user with email and password.
    
    Args:
        email: User's email address
        password: User's password (will be hashed)
        
    Returns:
        Created User object
        
    Raises:
        ValueError: If email is invalid or already exists
    """
    # Implementation
```

### Frontend (TypeScript/React)
- Use **TypeScript** for type safety
- Follow **React hooks** best practices
- Write **functional components**
- Use **meaningful component names**
- Add **PropTypes** or TypeScript interfaces

```typescript
interface UserFormProps {
  onSubmit: (data: UserFormData) => void;
  isLoading: boolean;
}

const UserForm: React.FC<UserFormProps> = ({ onSubmit, isLoading }) => {
  // Implementation
};
```

## Testing Requirements

- Minimum **90% code coverage**
- Write **unit tests** for utilities and services
- Write **integration tests** for APIs
- Write **E2E tests** for critical user flows

```bash
# Backend
pytest --cov=app tests/

# Frontend
npm test -- --coverage
```

## Commit Messages

Use clear, descriptive commit messages:

```
format: [Type] Brief description (50 chars max)

Detailed explanation if needed (wrap at 72 chars).
Fix #issue-number if applicable.

Types:
- feat: New feature
- fix: Bug fix
- refactor: Code refactoring
- docs: Documentation
- test: Tests
- chore: Maintenance
```

Example:
```
feat: Add JWT authentication middleware

Implement JWT token validation for protected routes.
- Add JWTBearer dependency
- Create token validation service
- Add tests for token validation

Fix #123
```

## Pull Request Process

1. **Ensure tests pass** locally
2. **Update documentation** if needed
3. **Keep PRs focused** on single feature/fix
4. **Write clear PR description** with:
   - What changes were made
   - Why they were made
   - How to test them
   - Screenshots (if UI changes)

## Linting & Formatting

### Backend
```bash
# Format code
black backend/

# Check style
flake8 backend/

# Type checking
mypy backend/
```

### Frontend
```bash
# Format code
npm run format

# Lint
npm run lint
```

## Documentation

- Update README.md for user-facing changes
- Update API documentation for new endpoints
- Add docstrings to all public functions
- Update CHANGELOG.md for notable changes

## Reporting Issues

When reporting bugs, include:
- **Description**: What's the problem?
- **Steps to reproduce**: How to trigger it?
- **Expected behavior**: What should happen?
- **Actual behavior**: What actually happens?
- **Environment**: OS, Python version, etc.
- **Screenshots/logs**: If applicable

## Feature Requests

When suggesting features:
- **Description**: What feature?
- **Use case**: Why is it needed?
- **Implementation ideas**: How might it work?
- **Examples**: Any reference implementations?

## Questions?

Open a discussion or issue on GitHub. We're happy to help!

---

Thank you for contributing! 🙏