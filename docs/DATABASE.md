# Phase 1 Database Schema

This document describes the PostgreSQL database schema for Booking Agent AI Phase 1.

## Overview

The database uses a **shared schema multi-tenancy model** with soft deletes for data recovery and audit trails. All tables include:
- `id`: Primary key (auto-increment)
- `created_at`: Creation timestamp (UTC)
- `updated_at`: Last update timestamp (UTC)
- `deleted_at`: Soft delete timestamp (NULL if active)

## Core Tables

### User Management

#### `user`
Core user account information with authentication credentials.

```sql
CREATE TABLE user (
    id SERIAL PRIMARY KEY,
    email VARCHAR(255) NOT NULL UNIQUE,
    password_hash VARCHAR(255) NOT NULL,
    first_name VARCHAR(100),
    last_name VARCHAR(100),
    is_active BOOLEAN DEFAULT TRUE,
    is_email_verified BOOLEAN DEFAULT FALSE,
    phone VARCHAR(20),
    google_id VARCHAR(255) UNIQUE,
    github_id VARCHAR(255) UNIQUE,
    last_login TIMESTAMP WITH TIME ZONE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    deleted_at TIMESTAMP WITH TIME ZONE
);

CREATE INDEX idx_user_email ON user(email);
CREATE INDEX idx_user_is_active ON user(is_active);
```

**Key Features:**
- Multiple authentication methods (email/password, Google, GitHub)
- Email verification tracking
- Last login tracking for analytics
- Soft delete for compliance

#### `role`
Role definitions for RBAC (Role-Based Access Control).

```sql
CREATE TABLE role (
    id SERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL UNIQUE,
    description TEXT,
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    deleted_at TIMESTAMP WITH TIME ZONE
);

CREATE INDEX idx_role_name ON role(name);
```

**Predefined Roles:**
- `admin`: Full system access
- `manager`: Team and task management
- `user`: Standard user access
- `guest`: Read-only access

#### `permission`
Individual permissions assigned to roles.

```sql
CREATE TABLE permission (
    id SERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL UNIQUE,
    description TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    deleted_at TIMESTAMP WITH TIME ZONE
);

CREATE INDEX idx_permission_name ON permission(name);
```

**Predefined Permissions:**
- `create_task`, `read_task`, `update_task`, `delete_task`
- `create_profile`, `read_profile`, `update_profile`, `delete_profile`
- `view_bookings`, `manage_bookings`
- `manage_users`, `manage_roles`, `manage_websites`

#### `user_role_association`
Many-to-many relationship between users and roles.

```sql
CREATE TABLE user_role_association (
    user_id INTEGER PRIMARY KEY REFERENCES user(id) ON DELETE CASCADE,
    role_id INTEGER PRIMARY KEY REFERENCES role(id) ON DELETE CASCADE
);
```

#### `role_permission_association`
Many-to-many relationship between roles and permissions.

```sql
CREATE TABLE role_permission_association (
    role_id INTEGER PRIMARY KEY REFERENCES role(id) ON DELETE CASCADE,
    permission_id INTEGER PRIMARY KEY REFERENCES permission(id) ON DELETE CASCADE
);
```

### Booking Management

#### `booking_task`
User-created booking task configuration and status tracking.

```sql
CREATE TABLE booking_task (
    id SERIAL PRIMARY KEY,
    user_id INTEGER NOT NULL REFERENCES user(id) ON DELETE CASCADE,
    website_id INTEGER NOT NULL REFERENCES website(id) ON DELETE RESTRICT,
    task_name VARCHAR(255) NOT NULL,
    category VARCHAR(100),
    booking_url VARCHAR(500) NOT NULL,
    booking_open_time TIMESTAMP WITH TIME ZONE,
    monitoring_start_time TIMESTAMP WITH TIME ZONE NOT NULL,
    monitoring_frequency INTEGER DEFAULT 60,  -- seconds
    booking_date TIMESTAMP WITH TIME ZONE,
    persons INTEGER DEFAULT 1,
    priority INTEGER DEFAULT 5,  -- 1-10 scale
    auto_login BOOLEAN DEFAULT FALSE,
    auto_fill BOOLEAN DEFAULT FALSE,
    payment_mode VARCHAR(50),
    retry_strategy VARCHAR(50) DEFAULT 'exponential',
    timezone VARCHAR(50) DEFAULT 'UTC',
    status VARCHAR(50) DEFAULT 'draft',
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    deleted_at TIMESTAMP WITH TIME ZONE
);

CREATE INDEX idx_booking_task_user_id ON booking_task(user_id);
CREATE INDEX idx_booking_task_status ON booking_task(status);
CREATE INDEX idx_booking_task_created_at ON booking_task(created_at);
```

#### `monitoring_job`
Active monitoring job instances (created when task runs).

```sql
CREATE TABLE monitoring_job (
    id SERIAL PRIMARY KEY,
    booking_task_id INTEGER NOT NULL REFERENCES booking_task(id) ON DELETE CASCADE,
    start_time TIMESTAMP WITH TIME ZONE NOT NULL,
    end_time TIMESTAMP WITH TIME ZONE,
    status VARCHAR(50) DEFAULT 'idle',
    check_count INTEGER DEFAULT 0,
    last_check_time TIMESTAMP WITH TIME ZONE,
    error_count INTEGER DEFAULT 0,
    last_error TEXT,
    metadata JSONB,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    deleted_at TIMESTAMP WITH TIME ZONE
);

CREATE INDEX idx_monitoring_job_status ON monitoring_job(status);
CREATE INDEX idx_monitoring_job_created_at ON monitoring_job(created_at);
```

#### `booking`
Completed or in-progress bookings.

```sql
CREATE TABLE booking (
    id SERIAL PRIMARY KEY,
    booking_task_id INTEGER NOT NULL REFERENCES booking_task(id) ON DELETE CASCADE,
    booking_reference VARCHAR(100) NOT NULL UNIQUE,
    booking_status VARCHAR(50) DEFAULT 'pending',
    booked_date TIMESTAMP WITH TIME ZONE,
    confirmation_number VARCHAR(100),
    amount NUMERIC(12, 2),
    currency VARCHAR(3) DEFAULT 'USD',
    payment_status VARCHAR(50),
    payment_method VARCHAR(50),
    vendor_response JSONB,
    notes TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    deleted_at TIMESTAMP WITH TIME ZONE
);

CREATE INDEX idx_booking_task_id ON booking(booking_task_id);
CREATE INDEX idx_booking_status ON booking(booking_status);
CREATE INDEX idx_booking_reference ON booking(booking_reference);
```

#### `booking_history`
Audit trail for booking state changes.

```sql
CREATE TABLE booking_history (
    id SERIAL PRIMARY KEY,
    booking_id INTEGER NOT NULL REFERENCES booking(id) ON DELETE CASCADE,
    event_type VARCHAR(100) NOT NULL,
    status_before VARCHAR(50),
    status_after VARCHAR(50),
    description TEXT,
    metadata JSONB,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    deleted_at TIMESTAMP WITH TIME ZONE
);

CREATE INDEX idx_booking_history_booking_id ON booking_history(booking_id);
CREATE INDEX idx_booking_history_created_at ON booking_history(created_at);
```

### User Profiles

#### `user_profile`
Extended user profile information.

```sql
CREATE TABLE user_profile (
    id SERIAL PRIMARY KEY,
    user_id INTEGER NOT NULL UNIQUE REFERENCES user(id) ON DELETE CASCADE,
    bio TEXT,
    avatar_url VARCHAR(500),
    phone VARCHAR(20),
    address VARCHAR(255),
    city VARCHAR(100),
    state VARCHAR(100),
    postal_code VARCHAR(20),
    country VARCHAR(100),
    date_of_birth DATE,
    language VARCHAR(10) DEFAULT 'en',
    timezone VARCHAR(50) DEFAULT 'UTC',
    metadata JSONB,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    deleted_at TIMESTAMP WITH TIME ZONE
);

CREATE INDEX idx_user_profile_user_id ON user_profile(user_id);
```

#### `booking_profile`
Saved profile for auto-filling booking forms.

```sql
CREATE TABLE booking_profile (
    id SERIAL PRIMARY KEY,
    user_id INTEGER NOT NULL REFERENCES user(id) ON DELETE CASCADE,
    profile_name VARCHAR(255) NOT NULL,
    first_name VARCHAR(100) NOT NULL,
    last_name VARCHAR(100) NOT NULL,
    email VARCHAR(255) NOT NULL,
    phone VARCHAR(20),
    date_of_birth DATE,
    nationality VARCHAR(100),
    gender VARCHAR(20),
    address VARCHAR(255),
    city VARCHAR(100),
    state VARCHAR(100),
    postal_code VARCHAR(20),
    country VARCHAR(100),
    is_default BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    deleted_at TIMESTAMP WITH TIME ZONE
);

CREATE INDEX idx_booking_profile_user_id ON booking_profile(user_id);
```

#### `saved_passenger`
Saved passenger information for multi-person bookings.

```sql
CREATE TABLE saved_passenger (
    id SERIAL PRIMARY KEY,
    booking_profile_id INTEGER NOT NULL REFERENCES booking_profile(id) ON DELETE CASCADE,
    passenger_type VARCHAR(50) DEFAULT 'adult',
    title VARCHAR(20),
    first_name VARCHAR(100) NOT NULL,
    last_name VARCHAR(100) NOT NULL,
    date_of_birth DATE,
    gender VARCHAR(20),
    passport_number VARCHAR(100),
    passport_country VARCHAR(100),
    passport_expiry DATE,
    national_id VARCHAR(100),
    email VARCHAR(255),
    phone VARCHAR(20),
    emergency_contact VARCHAR(255),
    emergency_phone VARCHAR(20),
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    deleted_at TIMESTAMP WITH TIME ZONE
);

CREATE INDEX idx_saved_passenger_profile_id ON saved_passenger(booking_profile_id);
```

### Website & Plugin Management

#### `website`
Supported websites for booking automation.

```sql
CREATE TABLE website (
    id SERIAL PRIMARY KEY,
    name VARCHAR(255) NOT NULL UNIQUE,
    url VARCHAR(500) NOT NULL,
    description TEXT,
    category VARCHAR(100) NOT NULL,
    is_active BOOLEAN DEFAULT TRUE,
    requires_authentication BOOLEAN DEFAULT FALSE,
    supports_auto_login BOOLEAN DEFAULT FALSE,
    supports_queue_detection BOOLEAN DEFAULT FALSE,
    metadata JSONB,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    deleted_at TIMESTAMP WITH TIME ZONE
);

CREATE INDEX idx_website_name ON website(name);
CREATE INDEX idx_website_category ON website(category);
CREATE INDEX idx_website_is_active ON website(is_active);
```

#### `website_plugin`
Plugin implementations for each website.

```sql
CREATE TABLE website_plugin (
    id SERIAL PRIMARY KEY,
    website_id INTEGER NOT NULL REFERENCES website(id) ON DELETE CASCADE,
    plugin_name VARCHAR(255) NOT NULL UNIQUE,
    version VARCHAR(20) DEFAULT '1.0.0',
    description TEXT,
    file_path VARCHAR(500) NOT NULL,
    is_active BOOLEAN DEFAULT TRUE,
    supported_features JSONB,
    config JSONB,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    deleted_at TIMESTAMP WITH TIME ZONE
);

CREATE INDEX idx_website_plugin_website_id ON website_plugin(website_id);
CREATE INDEX idx_website_plugin_name ON website_plugin(plugin_name);
```

## Relationships Overview

```
user (1) ------ (M) user_role_association ------ (1) role
 (1) ------ (M) booking_task
 (1) ------ (1) user_profile
 (1) ------ (M) booking_profile

role (1) ------ (M) role_permission_association ------ (1) permission

booking_task (1) ------ (M) monitoring_job
 (1) ------ (M) booking
 (M) ------ (1) website

booking (1) ------ (M) booking_history

booking_profile (1) ------ (M) saved_passenger

website (1) ------ (M) website_plugin
```

## Performance Considerations

### Indexes
- Composite indexes on frequently queried columns
- Partial indexes on soft-deleted records
- Index on `(user_id, status)` for task filtering
- Index on `(booking_task_id, created_at)` for booking history

### Partitioning Strategy (Future)
For tables exceeding 100M rows:
- Partition `booking_history` by date (monthly)
- Partition `monitoring_job` by date (monthly)
- Partition `booking` by booking_date (monthly)

### Query Optimization
- All foreign key queries use indexes
- Soft delete filtering with `WHERE deleted_at IS NULL`
- Connection pooling configured in application

## Migration Management

Use Alembic for schema migrations:

```bash
# Create new migration
alembic revision --autogenerate -m "description"

# Apply migrations
alembic upgrade head

# Rollback
alembic downgrade -1
```

## Backup & Recovery

### Automated Backups
```bash
# Daily full backup
pg_dump booking_agent_ai | gzip > backup_$(date +%Y%m%d).sql.gz

# Point-in-time recovery
WAL archiving enabled for PITR
```

### Data Retention Policy
- User data: Indefinite (with soft delete option)
- Booking history: 7 years (legal compliance)
- Monitoring jobs: 1 year (then archive)
- Audit logs: 3 years

Next Phase: See [API.md](./API.md) for REST API specifications.