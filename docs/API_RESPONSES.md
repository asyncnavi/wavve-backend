# API Response Structure

This document describes the standardized response structure used throughout the Wavve Backend API.

## Overview

All API responses follow a consistent structure to make client-side handling predictable and straightforward.

## Response Format

### Success Response

```json
{
  "success": true,
  "message": "Optional success message",
  "data": {
    // Response data here
  }
}
```

### Error Response

```json
{
  "success": false,
  "error": {
    "code": "error_code",
    "message": "Human-readable error message",
    "details": {
      // Optional additional error information
    }
  }
}
```

## Success Responses

### Simple Success

When an operation succeeds with data:

```json
{
  "success": true,
  "data": {
    "user": {
      "id": "uuid",
      "email": "student@stanford.edu",
      "verified": true
    }
  }
}
```

### Success with Message

When you want to provide additional context:

```json
{
  "success": true,
  "message": "User created successfully",
  "data": {
    "user": {
      "id": "uuid",
      "email": "student@stanford.edu"
    }
  }
}
```

### Message Only

For operations that don't return data:

```json
{
  "success": true,
  "message": "Logout successful"
}
```

### Paginated Response

For list endpoints with pagination:

```json
{
  "success": true,
  "data": [
    { "id": "1", "name": "Item 1" },
    { "id": "2", "name": "Item 2" }
  ],
  "pagination": {
    "page": 1,
    "per_page": 20,
    "total": 100,
    "total_pages": 5
  }
}
```

## Error Responses

### Basic Error

```json
{
  "success": false,
  "error": {
    "code": "unauthorized",
    "message": "Authentication is required to access this resource"
  }
}
```

### Error with Details

For validation errors or errors requiring additional context:

```json
{
  "success": false,
  "error": {
    "code": "validation_error",
    "message": "Validation failed",
    "details": {
      "email": ["is required", "must be a valid email"],
      "password": ["is too short (minimum is 8 characters)"]
    }
  }
}
```

### Rate Limit Error

```json
{
  "success": false,
  "error": {
    "code": "rate_limit_exceeded",
    "message": "Too many requests. Please try again later",
    "details": {
      "retry_after": 3600
    }
  }
}
```

## Error Codes

### Authentication Errors (401)
- `unauthorized` - Authentication required
- `invalid_credentials` - Wrong email/password
- `invalid_token` - Invalid JWT token
- `expired_token` - Token has expired
- `session_expired` - Session no longer valid
- `session_not_found` - Session doesn't exist

### Authorization Errors (403)
- `forbidden` - Not allowed to access resource
- `email_not_verified` - Email verification required
- `account_locked` - Account temporarily locked
- `otp_attempts_exceeded` - Too many OTP attempts
- `insufficient_permissions` - Lacks required permissions

### Validation Errors (400, 422)
- `bad_request` - Malformed request
- `validation_error` - Input validation failed
- `invalid_input` - Invalid input provided
- `invalid_otp` - OTP code is incorrect
- `expired_otp` - OTP code has expired

### Resource Errors (404, 409)
- `not_found` - Resource doesn't exist
- `user_not_found` - User doesn't exist
- `conflict` - Resource conflict
- `email_already_exists` - Email already registered
- `duplicate_resource` - Resource already exists

### Rate Limiting (429)
- `rate_limit_exceeded` - Too many requests

### Server Errors (500, 503)
- `internal_server_error` - Unexpected server error
- `service_unavailable` - Service temporarily unavailable

## HTTP Status Codes

| Status Code | Meaning | Usage |
|-------------|---------|-------|
| 200 | OK | Successful GET, PUT, PATCH requests |
| 201 | Created | Successful POST creating new resource |
| 204 | No Content | Successful DELETE or operation with no response body |
| 400 | Bad Request | Invalid request format or parameters |
| 401 | Unauthorized | Authentication required or failed |
| 403 | Forbidden | Authenticated but not authorized |
| 404 | Not Found | Resource doesn't exist |
| 409 | Conflict | Resource conflict (duplicate email, etc.) |
| 422 | Unprocessable Entity | Validation errors |
| 429 | Too Many Requests | Rate limit exceeded |
| 500 | Internal Server Error | Unexpected server error |
| 503 | Service Unavailable | Service temporarily down |

## Usage in Controllers

### Using Response Helper

```elixir
defmodule WavveBackendWeb.AuthController do
  use WavveBackendWeb, :controller
  alias WavveBackendWeb.Response

  def login(conn, %{"email" => email, "password" => password}) do
    case Accounts.authenticate(email, password) do
      {:ok, %{user: user, tokens: tokens}} ->
        Response.success(conn, %{user: user, tokens: tokens}, "Login successful")

      {:error, :invalid_credentials} ->
        Response.error(conn, :unauthorized, "Invalid email or password")

      {:error, :account_locked} ->
        Response.error(conn, :forbidden, "Account is temporarily locked")
    end
  end
end
```

### Using Fallback Controller

```elixir
defmodule WavveBackendWeb.AuthController do
  use WavveBackendWeb, :controller
  
  action_fallback WavveBackendWeb.FallbackController

  def create_user(conn, params) do
    # Returns {:ok, user} or {:error, changeset}
    # Fallback controller handles errors automatically
    with {:ok, user} <- Accounts.create_user(params) do
      Response.success(conn, %{user: user}, "User created", 201)
    end
  end
end
```

## Client-Side Handling

### TypeScript Interface

```typescript
interface SuccessResponse<T = any> {
  success: true;
  message?: string;
  data: T;
  pagination?: PaginationMeta;
}

interface ErrorResponse {
  success: false;
  error: {
    code: string;
    message: string;
    details?: Record<string, any>;
  };
}

type ApiResponse<T = any> = SuccessResponse<T> | ErrorResponse;

// Usage
async function login(email: string, password: string) {
  const response = await fetch('/api/auth/login', {
    method: 'POST',
    body: JSON.stringify({ email, password }),
  });

  const data: ApiResponse<{ user: User; tokens: Tokens }> = await response.json();

  if (data.success) {
    // TypeScript knows data has 'data' property
    console.log(data.data.user);
  } else {
    // TypeScript knows data has 'error' property
    console.error(data.error.message);
  }
}
```

### JavaScript Example

```javascript
// Check response structure
fetch('/api/auth/login', {
  method: 'POST',
  headers: { 'Content-Type': 'application/json' },
  body: JSON.stringify({ email, password })
})
  .then(res => res.json())
  .then(data => {
    if (data.success) {
      console.log('Login successful:', data.data);
      if (data.message) {
        showNotification(data.message);
      }
    } else {
      console.error('Login failed:', data.error.message);
      handleError(data.error);
    }
  });
```

## Best Practices

1. **Always check the `success` field first** - This determines if the operation succeeded or failed.

2. **Use appropriate HTTP status codes** - Status codes should reflect the actual outcome.

3. **Provide meaningful error messages** - Messages should help users understand what went wrong.

4. **Include details for validation errors** - Help clients display field-specific errors.

5. **Don't expose sensitive information** - Error messages shouldn't leak system details or security information.

6. **Be consistent** - Always use the same structure across all endpoints.

7. **Use error codes for programmatic handling** - Codes allow clients to handle specific errors differently.

8. **Include retry information for rate limits** - Help clients know when they can retry.

## Testing Responses

```elixir
# In tests
test "returns success response on valid login", %{conn: conn} do
  response =
    conn
    |> post("/api/auth/login", %{email: "test@example.edu", password: "password123"})
    |> json_response(200)

  assert response["success"] == true
  assert Map.has_key?(response, "data")
  assert Map.has_key?(response["data"], "user")
  assert Map.has_key?(response["data"], "tokens")
end

test "returns error response on invalid credentials", %{conn: conn} do
  response =
    conn
    |> post("/api/auth/login", %{email: "test@example.edu", password: "wrong"})
    |> json_response(401)

  assert response["success"] == false
  assert response["error"]["code"] == "unauthorized"
  assert response["error"]["message"] =~ "Invalid"
end
```

## Migration from Old Format

If you're migrating from a different response format:

**Old Format:**
```json
{
  "user": { "id": "123" },
  "token": "abc"
}
```

**New Format:**
```json
{
  "success": true,
  "data": {
    "user": { "id": "123" },
    "token": "abc"
  }
}
```

The `success` field makes it immediately clear if the operation succeeded, and nesting data under `data` provides a consistent structure.