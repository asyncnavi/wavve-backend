# Environment Setup

## Overview

Wavve Backend uses environment-specific configuration files to manage settings across development, staging, and production environments.

## Quick Start

### First Time Setup

```bash
# Switch to development environment
./env_manager.sh switch dev

# Generate secret key
mix phx.gen.secret

# Edit .env and add the generated SECRET_KEY_BASE
vim .env
```

### Environment Files

| File | Purpose | In Git? |
|------|---------|---------|
| `.env` | Active environment config | No (gitignored) |
| `.env.dev` | Development defaults | Yes (safe values) |
| `.env.staging` | Staging template | Yes (template only) |
| `.env.prod` | Production template | Yes (template only) |
| `.env.example` | Documentation template | Yes |

## Switching Environments

### Using Environment Manager (Recommended)

```bash
# Switch environments
./env_manager.sh switch dev
./env_manager.sh switch staging
./env_manager.sh switch prod

# View current environment
./env_manager.sh current

# List available environments
./env_manager.sh list

# Generate new secret key
./env_manager.sh secret
```

### Using Mix Aliases

```bash
mix env.dev
mix env.staging
mix env.prod
```

## Configuration Variables

### Required for Production

```bash
DATABASE_URL=ecto://user:pass@host/database
SECRET_KEY_BASE=<generated with mix phx.gen.secret>
PHX_HOST=your-domain.com
```

### Optional (with defaults)

```bash
PORT=4000
POOL_SIZE=10
PHX_SERVER=true
ECTO_IPV6=false
```

### Database (Alternative to DATABASE_URL)

```bash
DB_USERNAME=postgres
DB_PASSWORD=postgres
DB_HOSTNAME=localhost
DB_NAME=wavve_backend_dev
```

## Configuration Flow

### Development

1. `config/config.exs` - Base configuration
2. `config/dev.exs` - Loads `.env` via dotenvy
3. Application starts with environment variables from `.env`

### Production

1. `config/config.exs` - Base configuration
2. `config/prod.exs` - Production compile-time settings
3. `config/runtime.exs` - Reads environment variables at runtime
4. Application starts

## Security Best Practices

1. **Never commit `.env`** - It's gitignored for security
2. **Generate unique secrets** per environment
3. **Use platform secrets** for production (not .env files)
4. **Rotate secrets** regularly
5. **Audit access** to production credentials

## Production Deployment

Do not copy `.env` files to production servers.

Instead, set environment variables through your deployment platform:

### Fly.io
```bash
fly secrets set SECRET_KEY_BASE=your_secret
fly secrets set DATABASE_URL=your_db_url
```

### Heroku
```bash
heroku config:set SECRET_KEY_BASE=your_secret
heroku config:set DATABASE_URL=your_db_url
```

### Docker
```bash
docker run -e SECRET_KEY_BASE=your_secret \
           -e DATABASE_URL=your_db_url \
           wavve_backend
```

## Troubleshooting

### Environment variables not loading

```bash
# Verify dotenvy is installed
mix deps.get

# Check .env exists
ls -la .env

# Verify current environment
./env_manager.sh current
```

### Database connection failed

```bash
# Verify PostgreSQL is running
pg_isready

# Check DATABASE_URL in .env
grep DATABASE_URL .env

# Test connection
psql $DATABASE_URL
```

### Port already in use

```bash
# Change PORT in .env
PORT=4001

# Or kill process on port
lsof -ti:4000 | xargs kill -9
```

### Wrong environment loaded

```bash
# Check MIX_ENV
echo $MIX_ENV

# Switch to correct environment
./env_manager.sh switch dev

# Restart shell if needed
```

## Adding New Environment Variables

1. Add to `.env.example` with documentation
2. Add to environment templates (`.env.dev`, etc.)
3. Update `config/dev.exs` or `config/runtime.exs` to use it
4. Document in this file
5. Notify team to update their `.env` files

## Team Workflow

### New Team Member Setup

```bash
# Clone repository
git clone <repo-url>
cd wavve_backend

# Install dependencies
mix deps.get

# Initialize environment
./env_manager.sh switch dev

# Generate secret
mix phx.gen.secret

# Update .env with your values
vim .env

# Setup database
mix ecto.setup
```

### Pulling Latest Changes

```bash
git pull

# Check for new environment variables
diff .env.example .env

# Update .env if needed
vim .env

# Update dependencies if needed
mix deps.get
```

## Additional Resources

- README.md - Project overview
- CONTRIBUTING.md - Contribution guidelines
- AGENTS.md - Code style and conventions