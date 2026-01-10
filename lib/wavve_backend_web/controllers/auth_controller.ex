defmodule WavveBackendWeb.AuthController do
  @moduledoc """
  Controller for authentication endpoints.
  Demonstrates usage of standardized response structure.
  """
  use WavveBackendWeb, :controller

  alias WavveBackend.Accounts
  alias WavveBackendWeb.Response

  # Set up fallback controller for handling errors
  action_fallback WavveBackendWeb.FallbackController

  @doc """
  User signup with university email.
  POST /api/auth/signup
  """
  def signup(conn, %{"email" => email, "password" => password} = params) do
    # Example implementation structure
    # case Accounts.register_user(%{email: email, password: password}) do
    #   {:ok, user} ->
    #     Response.success(conn, %{user: user}, "Registration successful. Check your email for verification code.", 201)
    #
    #   {:error, :email_already_exists} ->
    #     Response.error(conn, :conflict, "This email is already registered")
    #
    #   {:error, :invalid_university_domain} ->
    #     Response.error(conn, :bad_request, "Email must be from a registered university domain")
    #
    #   {:error, %Ecto.Changeset{} = changeset} ->
    #     # Fallback controller will handle this
    #     {:error, changeset}
    # end

    # Placeholder response for now
    Response.success(
      conn,
      %{
        user: %{
          id: "uuid-placeholder",
          email: email,
          verified: false
        }
      },
      "Registration successful. Check your email for verification code.",
      201
    )
  end

  def signup(conn, _params) do
    Response.error(conn, :bad_request, "Email and password are required")
  end

  @doc """
  Verify email with OTP code.
  POST /api/auth/verify-email
  """
  def verify_email(conn, %{"email" => email, "code" => code}) do
    # Example implementation structure
    # case Accounts.verify_email(email, code) do
    #   {:ok, %{user: user, tokens: tokens}} ->
    #     Response.success(conn, %{user: user, tokens: tokens}, "Email verified successfully")
    #
    #   {:error, :invalid_otp} ->
    #     Response.error(conn, :bad_request, "Invalid verification code")
    #
    #   {:error, :expired_otp} ->
    #     Response.error(conn, :bad_request, "Verification code has expired")
    #
    #   {:error, :otp_attempts_exceeded} ->
    #     Response.error(conn, :forbidden, "Too many failed attempts. Request a new code")
    #
    #   {:error, :user_not_found} ->
    #     {:error, :not_found}  # Fallback controller will handle
    # end

    Response.success(conn, %{
      user: %{id: "uuid", email: email, verified: true},
      tokens: %{
        access_token: "jwt_token_placeholder",
        refresh_token: "refresh_token_placeholder"
      }
    })
  end

  def verify_email(conn, _params) do
    Response.error(conn, :bad_request, "Email and code are required")
  end

  @doc """
  Resend OTP verification code.
  POST /api/auth/resend-otp
  """
  def resend_otp(conn, %{"email" => email}) do
    # Example implementation structure
    # case Accounts.resend_otp(email) do
    #   {:ok, _} ->
    #     Response.message(conn, "Verification code sent. Check your email.")
    #
    #   {:error, :rate_limit_exceeded, retry_after} ->
    #     Response.rate_limit(conn, retry_after, "Too many requests. Try again later")
    #
    #   {:error, :user_not_found} ->
    #     {:error, :not_found}
    #
    #   {:error, :already_verified} ->
    #     Response.error(conn, :bad_request, "Email is already verified")
    # end

    Response.message(conn, "Verification code sent. Check your email.")
  end

  def resend_otp(conn, _params) do
    Response.error(conn, :bad_request, "Email is required")
  end

  @doc """
  User login.
  POST /api/auth/login
  """
  def login(conn, %{"email" => email, "password" => password} = params) do
    # Example implementation structure
    # device_info = extract_device_info(conn, params)
    #
    # case Accounts.authenticate(email, password, device_info) do
    #   {:ok, %{user: user, tokens: tokens, session: session}} ->
    #     Response.success(conn, %{user: user, tokens: tokens}, "Login successful")
    #
    #   {:error, :invalid_credentials} ->
    #     Response.error(conn, :unauthorized, "Invalid email or password")
    #
    #   {:error, :email_not_verified} ->
    #     Response.error(conn, :forbidden, "Please verify your email before logging in")
    #
    #   {:error, :account_locked, locked_until} ->
    #     Response.error(
    #       conn,
    #       :forbidden,
    #       "Account locked due to too many failed login attempts",
    #       %{locked_until: locked_until}
    #     )
    #
    #   {:error, :rate_limit_exceeded, retry_after} ->
    #     Response.rate_limit(conn, retry_after)
    # end

    Response.success(conn, %{
      user: %{
        id: "uuid",
        email: email,
        role: "student",
        verified: true
      },
      tokens: %{
        access_token: "jwt_access_token",
        refresh_token: "jwt_refresh_token",
        expires_in: 604_800
      }
    })
  end

  def login(conn, _params) do
    Response.error(conn, :bad_request, "Email and password are required")
  end

  @doc """
  Get current authenticated user.
  GET /api/auth/me
  """
  def show(conn, _params) do
    # This would be called after authentication middleware
    # user = conn.assigns.current_user
    #
    # Response.success(conn, %{user: user})

    Response.success(conn, %{
      user: %{
        id: "uuid",
        email: "student@example.edu",
        role: "student",
        verified: true
      }
    })
  end

  @doc """
  Logout current session.
  POST /api/auth/logout
  """
  def logout(conn, _params) do
    # session_id = conn.assigns.current_session_id
    #
    # case Accounts.logout(session_id) do
    #   {:ok, _} ->
    #     Response.message(conn, "Logged out successfully")
    #
    #   {:error, :session_not_found} ->
    #     Response.error(conn, :unauthorized, "Session not found")
    # end

    Response.message(conn, "Logged out successfully")
  end

  @doc """
  Refresh access token.
  POST /api/auth/refresh
  """
  def refresh(conn, %{"refresh_token" => refresh_token}) do
    # case Accounts.refresh_token(refresh_token) do
    #   {:ok, %{access_token: access_token}} ->
    #     Response.success(conn, %{
    #       access_token: access_token,
    #       expires_in: 604_800
    #     })
    #
    #   {:error, :invalid_token} ->
    #     Response.error(conn, :unauthorized, "Invalid refresh token")
    #
    #   {:error, :expired_token} ->
    #     Response.error(conn, :unauthorized, "Refresh token has expired")
    # end

    Response.success(conn, %{
      access_token: "new_jwt_access_token",
      expires_in: 604_800
    })
  end

  def refresh(conn, _params) do
    Response.error(conn, :bad_request, "Refresh token is required")
  end

  @doc """
  List all active sessions for current user.
  GET /api/auth/sessions
  """
  def list_sessions(conn, _params) do
    # user_id = conn.assigns.current_user.id
    # current_session_id = conn.assigns.current_session_id
    #
    # sessions = Accounts.list_user_sessions(user_id, current_session_id)
    #
    # Response.success(conn, %{sessions: sessions})

    Response.success(conn, %{
      sessions: [
        %{
          id: "session_uuid_1",
          device_type: "mobile",
          last_active: "2026-01-10T12:00:00Z",
          current: true
        },
        %{
          id: "session_uuid_2",
          device_type: "desktop",
          last_active: "2026-01-09T15:30:00Z",
          current: false
        }
      ]
    })
  end

  @doc """
  Revoke a specific session.
  POST /api/auth/revoke-session/:id
  """
  def revoke_session(conn, %{"id" => session_id}) do
    # user_id = conn.assigns.current_user.id
    #
    # case Accounts.revoke_session(session_id, user_id) do
    #   {:ok, _} ->
    #     Response.message(conn, "Session revoked successfully")
    #
    #   {:error, :not_found} ->
    #     Response.error(conn, :not_found, "Session not found")
    #
    #   {:error, :forbidden} ->
    #     Response.error(conn, :forbidden, "Cannot revoke this session")
    # end

    Response.message(conn, "Session revoked successfully")
  end

  @doc """
  Revoke all other sessions (keep current).
  POST /api/auth/revoke-all-sessions
  """
  def revoke_all_sessions(conn, _params) do
    # user_id = conn.assigns.current_user.id
    # current_session_id = conn.assigns.current_session_id
    #
    # case Accounts.revoke_all_sessions(user_id, except: current_session_id) do
    #   {:ok, count} ->
    #     Response.message(conn, "#{count} session(s) revoked successfully")
    # end

    Response.message(conn, "All other sessions revoked successfully")
  end

  # Private helper functions

  # defp extract_device_info(conn, params) do
  #   %{
  #     device_id: params["device_id"],
  #     device_type: params["device_type"] || "unknown",
  #     user_agent: get_req_header(conn, "user-agent") |> List.first(),
  #     ip_address: get_peer_ip(conn)
  #   }
  # end
  #
  # defp get_peer_ip(conn) do
  #   case get_req_header(conn, "x-forwarded-for") do
  #     [ip | _] -> ip
  #     [] -> to_string(:inet_parse.ntoa(conn.remote_ip))
  #   end
  # end
end
