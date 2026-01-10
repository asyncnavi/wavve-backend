# Contributing to Wavve Backend

Thank you for your interest in contributing to Wavve! This guide will help you get started.

## Code of Conduct

Be respectful, inclusive, and professional. We're building a community for college students - let's set a good example.

## Getting Started

### 1. Set Up Your Development Environment

```bash
# Fork and clone the repository
git clone https://github.com/your-username/wavve_backend.git
cd wavve_backend

# Install dependencies
mix deps.get

# Set up environment
./env_manager.sh switch dev
mix phx.gen.secret  # Copy this to your .env file

# Set up database
mix ecto.setup

# Run tests to verify setup
mix test
```

### 2. Find Something to Work On

- Check [open issues](../../issues) for tasks
- Look for `good-first-issue` labels for beginner-friendly tasks
- Review the "What Needs to Be Done" section in README.md
- Propose new features via issues before implementing

### 3. Create a Branch

```bash
git checkout -b feature/your-feature-name
# or
git checkout -b fix/bug-description
```

Use descriptive branch names:
- `feature/oauth-google` - New features
- `fix/session-expiry` - Bug fixes
- `docs/api-endpoints` - Documentation
- `refactor/auth-logic` - Code improvements

## Development Workflow

### Writing Code

1. **Follow Elixir conventions**
   - Use `snake_case` for variables and functions
   - Use `PascalCase` for module names
   - Pattern match instead of conditionals when possible
   - Keep functions small and focused

2. **Follow Phoenix conventions**
   - Controllers handle HTTP requests
   - Contexts contain business logic
   - Schemas define database tables
   - See `AGENTS.md` for project-specific rules

3. **Write clear code**
   ```elixir
   # Good
   def verify_university_email(email) do
     email
     |> extract_domain()
     |> find_university_by_domain()
     |> validate_domain_status()
   end

   # Avoid
   def verify(e) do
     # Complex logic without explanation
   end
   ```

### Testing

Write tests for all new features:

```bash
# Run all tests
mix test

# Run specific test file
mix test test/wavve_backend/accounts_test.exs

# Run specific test
mix test test/wavve_backend/accounts_test.exs:42
```

Test examples:

```elixir
defmodule WavveBackend.AccountsTest do
  use WavveBackend.DataCase

  describe "register_user/1" do
    test "creates user with valid university email" do
      attrs = %{email: "student@stanford.edu", password: "secure123"}
      assert {:ok, user} = Accounts.register_user(attrs)
      assert user.email == "student@stanford.edu"
    end

    test "rejects non-university email" do
      attrs = %{email: "user@gmail.com", password: "secure123"}
      assert {:error, changeset} = Accounts.register_user(attrs)
    end
  end
end
```

### Code Quality

Before committing, run:

```bash
# Format code
mix format

# Run all checks
mix precommit
```

This runs:
- Compilation with warnings as errors
- Code formatting verification
- Unused dependency cleanup
- Full test suite

## Pull Request Process

### 1. Prepare Your Changes

```bash
# Make sure you're up to date
git fetch upstream
git rebase upstream/main

# Run checks
mix precommit

# Commit with clear messages
git commit -m "Add OAuth Google authentication"
```

### 2. Commit Messages

Write clear, concise commit messages:

```
Good:
- "Add email verification with OTP"
- "Fix session expiry bug in SessionController"
- "Refactor user registration logic"
- "Update API documentation for auth endpoints"

Avoid:
- "fix bug"
- "updates"
- "WIP"
```

### 3. Push and Create PR

```bash
git push origin feature/your-feature-name
```

Then create a Pull Request with:

**Title**: Clear, descriptive summary

**Description**:
```markdown
## What does this PR do?
Brief explanation of changes

## How to test
Steps to verify the changes work

## Related Issues
Closes #123
```

### 4. Code Review

- Respond to feedback promptly
- Make requested changes in new commits
- Don't force-push after review starts
- Mark conversations as resolved when addressed

## Development Guidelines

### API Endpoints

Follow RESTful conventions:

```elixir
# routes.ex
post "/api/auth/signup", AuthController, :signup
post "/api/auth/login", AuthController, :login
post "/api/auth/logout", AuthController, :logout
get "/api/auth/me", AuthController, :show
```

Return consistent JSON responses:

```elixir
# Success
%{
  success: true,
  data: %{user: user_data}
}

# Error
%{
  success: false,
  error: %{
    message: "Invalid credentials",
    code: "auth_failed"
  }
}
```

### Database Migrations

```bash
# Create migration
mix ecto.gen.migration create_posts

# Write reversible migrations
def change do
  create table(:posts, primary_key: false) do
    add :id, :binary_id, primary_key: true
    add :content, :text, null: false
    add :user_id, references(:users, type: :binary_id)
    
    timestamps()
  end
  
  create index(:posts, [:user_id])
end
```

### Context Modules

Keep business logic in contexts:

```elixir
defmodule WavveBackend.Accounts do
  @moduledoc """
  Authentication and user management context.
  """

  def register_user(attrs) do
    # Validation
    # Business logic
    # Database operations
  end

  def verify_email(email, code) do
    # OTP verification logic
  end
end
```

### Security

- Never commit secrets or credentials
- Hash passwords with Bcrypt or Argon2
- Validate all user input
- Use parameterized queries (Ecto handles this)
- Implement rate limiting for sensitive endpoints
- Log security events

## Areas That Need Help

### High Priority - Authentication

**Backend Logic**
- User registration with university email validation
- OTP generation, storage, and verification
- Session creation and management
- OAuth provider integration (Google, Microsoft)
- JWT token generation and validation

**API Endpoints**
- POST /api/auth/signup
- POST /api/auth/verify-email
- POST /api/auth/login
- POST /api/auth/oauth/:provider
- POST /api/auth/logout
- GET /api/auth/me

**Testing**
- Unit tests for authentication logic
- Integration tests for API endpoints
- Security testing

### Medium Priority - Infrastructure

- API documentation with OpenAPI/Swagger
- Rate limiting middleware
- Request logging
- Error tracking setup
- CI/CD pipeline configuration

### Future Features

See the roadmap in README.md for upcoming features like user profiles, social features, organizations, events, and discussions.

## Questions?

- Open an issue for feature discussions
- Ask in pull request comments for code-specific questions
- Check existing issues and PRs for similar work

## Resources

**Elixir & Phoenix**
- [Elixir Getting Started](https://elixir-lang.org/getting-started/introduction.html)
- [Phoenix Guides](https://hexdocs.pm/phoenix/overview.html)
- [Ecto Documentation](https://hexdocs.pm/ecto/Ecto.html)

**Project Specific**
- README.md - Project overview and setup
- AGENTS.md - Phoenix and Elixir guidelines
- ENV_SETUP.md - Environment configuration

Thank you for contributing to Wavve!