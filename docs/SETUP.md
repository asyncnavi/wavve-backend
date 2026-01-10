# Setup Guide

Complete setup instructions for getting Wavve Backend running on your local machine.

## Prerequisites

Before you begin, install these tools:

1. **Elixir 1.15+** and **Erlang/OTP 26+**
   - macOS: `brew install elixir`
   - Linux: Follow [official guide](https://elixir-lang.org/install.html)
   - Windows: Use [installer](https://elixir-lang.org/install.html#windows)

2. **PostgreSQL 14+**
   - macOS: `brew install postgresql@14 && brew services start postgresql`
   - Linux: `sudo apt-get install postgresql postgresql-contrib`
   - Windows: [Download installer](https://www.postgresql.org/download/windows/)

3. **Git**
   - macOS: `brew install git`
   - Linux: `sudo apt-get install git`
   - Windows: [Download installer](https://git-scm.com/download/win)

Verify installations:
```bash
elixir --version  # Should show 1.15+
psql --version    # Should show 14+
git --version
```

## Installation

### Step 1: Get the Code

```bash
# Fork the repository on GitHub first, then:
git clone https://github.com/YOUR_USERNAME/wavve_backend.git
cd wavve_backend
```

### Step 2: Install Dependencies

```bash
mix deps.get
```

This downloads all required Elixir packages.

### Step 3: Configure Environment

```bash
# Copy development environment
./env_manager.sh switch dev

# Generate a secret key
mix phx.gen.secret
```

Copy the generated secret, then:

```bash
# Edit .env file
vim .env  # or use nano, code, etc.
```

Find the line `SECRET_KEY_BASE=` and paste your generated secret after the `=` sign.

Example:
```
SECRET_KEY_BASE=your_generated_secret_here_very_long_string
```

Save and close the file.

### Step 4: Create Database

Make sure PostgreSQL is running, then:

```bash
# Create database and run migrations
mix ecto.setup
```

This command:
- Creates the database
- Runs all migrations
- Seeds initial data (if any)

If you get a database connection error, check:
- PostgreSQL is running: `pg_isready`
- Default credentials in `.env` match your setup (default: postgres/postgres)

### Step 5: Start the Server

```bash
mix phx.server
```

You should see:
```
[info] Running WavveBackendWeb.Endpoint with Bandit 1.x.x at 127.0.0.1:4000
```

Visit http://localhost:4000 in your browser. You should see a response (the API is currently empty but the server is running).

## Verification

Run tests to verify everything is working:

```bash
mix test
```

All tests should pass.

## Common Issues

### Issue: "Could not connect to database"

**Solution:**
1. Check PostgreSQL is running: `pg_isready`
2. Verify credentials in `.env` file
3. Try connecting manually: `psql -U postgres -h localhost`

### Issue: "Port 4000 already in use"

**Solution:**
```bash
# Option 1: Kill the process
lsof -ti:4000 | xargs kill -9

# Option 2: Change port in .env
echo "PORT=4001" >> .env
```

### Issue: "mix: command not found"

**Solution:**
Elixir is not installed or not in PATH. Reinstall Elixir and ensure it's in your PATH.

### Issue: Dependencies won't compile

**Solution:**
```bash
# Clean and reinstall
mix deps.clean --all
mix deps.get
mix compile
```

## Next Steps

1. Read [CONTRIBUTING.md](CONTRIBUTING.md) to learn how to contribute
2. Check [PROJECT_STATUS.md](PROJECT_STATUS.md) to see what needs to be done
3. Pick an issue and start coding!

## Development Workflow

### Making Changes

```bash
# Create a new branch
git checkout -b feature/your-feature

# Make your changes
# Edit files...

# Run tests
mix test

# Format code
mix format

# Run all checks
mix precommit

# Commit and push
git add .
git commit -m "Your descriptive commit message"
git push origin feature/your-feature
```

### Database Changes

```bash
# Create a new migration
mix ecto.gen.migration add_something

# Edit the migration file in priv/repo/migrations/
# Then run:
mix ecto.migrate

# To undo last migration:
mix ecto.rollback
```

### Useful Commands

```bash
# Interactive shell with application loaded
iex -S mix phx.server

# Run specific test file
mix test test/wavve_backend/accounts_test.exs

# Reset database (drops, creates, migrates, seeds)
mix ecto.reset

# Check code formatting
mix format --check-formatted
```

## Getting Help

- Check existing [Issues](../../issues)
- Read [CONTRIBUTING.md](CONTRIBUTING.md)
- Review [ENVIRONMENT.md](ENVIRONMENT.md) for config issues
- Ask in [Discussions](../../discussions)

## Development Tools (Optional)

Recommended tools for better development experience:

- **VS Code** with ElixirLS extension
- **TablePlus** or **pgAdmin** for database management
- **Postman** or **Insomnia** for API testing
- **Git GUI** like GitKraken or GitHub Desktop

Ready to contribute? Head to [CONTRIBUTING.md](CONTRIBUTING.md)!