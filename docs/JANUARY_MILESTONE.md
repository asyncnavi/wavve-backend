# January 2026 Milestone: Authentication & University Verification

## Goal

Build a secure authentication system that verifies college students through university email domains.

## Success Criteria

- Students can register with university email addresses
- Email verification works via OTP codes
- Students can log in and manage sessions
- Multi-device session management
- Rate limiting and security measures in place
- Comprehensive test coverage

## Weekly Breakdown

### Week 1-2: User Registration & Email Verification (Jan 1-14)

**Focus**: Core registration and OTP-based email verification

**Tasks**:
- [ ] Implement user registration endpoint (POST /api/auth/signup)
  - Validate university email against university_domains table
  - Check if email already registered
  - Hash password with Bcrypt/Argon2
  - Create user record with unverified status
  - Generate OTP code
  
- [ ] Build OTP system
  - Generate 6-digit OTP codes
  - Hash and store in otp_tokens table
  - Set expiration time (15 minutes)
  - Rate limit OTP generation (max 3 per hour per email)
  
- [ ] Email delivery setup
  - Configure Swoosh for email sending
  - Create email templates for OTP
  - Set up SMTP or email service integration
  
- [ ] Email verification endpoint (POST /api/auth/verify-email)
  - Validate OTP code
  - Check expiration
  - Track failed attempts (max 5)
  - Mark user as verified
  - Create initial session
  
- [ ] Resend OTP endpoint (POST /api/auth/resend-otp)
  - Rate limiting
  - Generate new OTP
  - Invalidate old OTP
  
**Tests**:
- Registration with valid/invalid university emails
- OTP generation and validation
- OTP expiration handling
- Rate limiting enforcement
- Email delivery (mocked in tests)

**Deliverable**: Users can register and verify their university email

### Week 3: Login & Session Management (Jan 15-21)

**Focus**: Authentication and session handling

**Tasks**:
- [ ] Login endpoint (POST /api/auth/login)
  - Email and password validation
  - Verify user is email-verified
  - Create new session record
  - Generate JWT access token
  - Generate refresh token
  - Track device information
  
- [ ] Session management
  - Store active sessions in sessions table
  - Track device_id, device_type, user_agent, ip_address
  - Implement session expiry (7 days for access, 30 days for refresh)
  - Multi-device support
  
- [ ] Current user endpoint (GET /api/auth/me)
  - Validate JWT token
  - Return user information
  
- [ ] Logout endpoint (POST /api/auth/logout)
  - Invalidate current session
  - Clear session from database
  
- [ ] Token refresh endpoint (POST /api/auth/refresh)
  - Validate refresh token
  - Generate new access token
  - Update session last_active timestamp
  
- [ ] Session listing (GET /api/auth/sessions)
  - List all active sessions for user
  - Show device info and last active time
  - Allow revoking other sessions
  
- [ ] Authentication middleware
  - Extract and validate JWT from Authorization header
  - Attach current user to conn
  - Handle token expiration gracefully

**Tests**:
- Login with valid/invalid credentials
- JWT generation and validation
- Session creation and tracking
- Multi-device session handling
- Token refresh flow
- Logout functionality

**Deliverable**: Complete login/logout flow with session management

### Week 4: Security & Polish (Jan 22-31)

**Focus**: Security hardening and final polish

**Tasks**:
- [ ] Security hardening
  - Rate limiting middleware (10 req/min for auth endpoints)
  - Brute force protection (lock account after 5 failed attempts)
  - Input validation and sanitization
  - CSRF protection
  
- [ ] Password security
  - Enforce password requirements (min 8 chars, complexity)
  - Password reset flow (POST /api/auth/forgot-password)
  - Password reset with token verification
  
- [ ] Account security endpoints
  - POST /api/auth/change-password
  - POST /api/auth/revoke-session/:id
  - POST /api/auth/revoke-all-sessions
  
- [ ] Logging and monitoring
  - Log authentication attempts
  - Log failed login attempts
  - Track suspicious activity
  
- [ ] Final polish
  - Error messages and handling
  - API documentation
  - Code cleanup and refactoring
  - Performance optimization

**Tests**:
- Rate limiting enforcement
- Brute force protection
- Password validation
- Security middleware
- Edge cases and error handling

**Deliverable**: Production-ready authentication system

## API Endpoints Summary

```
POST   /api/auth/signup              - Register with university email
POST   /api/auth/verify-email        - Verify email with OTP
POST   /api/auth/resend-otp          - Resend OTP code
POST   /api/auth/login               - Login with email/password
POST   /api/auth/logout              - End current session
GET    /api/auth/me                  - Get current user info
POST   /api/auth/refresh             - Refresh access token
GET    /api/auth/sessions            - List active sessions
POST   /api/auth/revoke-session/:id  - Revoke specific session
POST   /api/auth/revoke-all-sessions - Revoke all other sessions
POST   /api/auth/forgot-password     - Request password reset
POST   /api/auth/reset-password      - Reset password with token
POST   /api/auth/change-password     - Change password (authenticated)
```

## Technical Requirements

### Dependencies to Add
- `bcrypt_elixir` or `argon2_elixir` - Password hashing
- `joken` - JWT token generation and validation

### Configuration
- JWT secret configuration
- Token expiration settings
- Email service configuration
- Rate limiting parameters

## Testing Strategy

- Unit tests for all business logic
- Integration tests for all API endpoints
- Security tests for rate limiting and brute force
- Edge case testing (expired tokens, invalid inputs)

## Definition of Done

- All endpoints implemented and tested
- Test coverage above 80%
- API documentation complete
- Code reviewed and approved
- Security measures in place
- Ready for February phase

## Resources

- [Phoenix Authentication Guide](https://hexdocs.pm/phoenix/authentication.html)
- [Joken Documentation](https://hexdocs.pm/joken)
- [OWASP Authentication Cheat Sheet](https://cheatsheetseries.owasp.org/cheatsheets/Authentication_Cheat_Sheet.html)

## Notes

OAuth integration and other advanced features will be introduced after core authentication is complete and tested.