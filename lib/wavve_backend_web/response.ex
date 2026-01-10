defmodule WavveBackendWeb.Response do
  @moduledoc """
  Helper module for building standardized API responses throughout the application.

  All responses follow the structure:

  Success:
  ```json
  {
    "success": true,
    "message": "optional message",
    "data": {...}
  }
  ```

  Error:
  ```json
  {
    "success": false,
    "error": {
      "code": "error_code",
      "message": "Error message",
      "details": {...} // optional
    }
  }
  ```

  ## Usage Examples

  In your controllers:

      # Success with data
      {:ok, user} = Accounts.create_user(params)
      Response.success(conn, user, "User created successfully")

      # Success with custom data structure
      Response.success(conn, %{user: user, token: token}, "Login successful")

      # Success with only message
      Response.message(conn, "Password reset email sent")

      # Error responses
      Response.error(conn, :not_found, "User not found")
      Response.error(conn, :validation_error, "Invalid input", %{email: ["is required"]})

      # With custom status
      Response.error(conn, :conflict, "Email already exists", 409)
  """

  import Plug.Conn
  import Phoenix.Controller

  @doc """
  Sends a successful response with data.

  ## Parameters
    - conn: The connection struct
    - data: The data to send (will be wrapped in a "data" key)
    - message: Optional success message
    - status: HTTP status code (default: 200)

  ## Examples

      Response.success(conn, %{user: user})
      Response.success(conn, %{user: user}, "User created successfully")
      Response.success(conn, %{user: user}, "User created successfully", 201)
  """
  def success(conn, data, message \\ nil, status \\ 200) do
    response =
      if message do
        %{
          success: true,
          message: message,
          data: data
        }
      else
        %{
          success: true,
          data: data
        }
      end

    conn
    |> put_status(status)
    |> json(response)
  end

  @doc """
  Sends a successful response with only a message (no data).

  ## Parameters
    - conn: The connection struct
    - message: Success message
    - status: HTTP status code (default: 200)

  ## Examples

      Response.message(conn, "Operation completed successfully")
      Response.message(conn, "Email sent", 200)
  """
  def message(conn, message, status \\ 200) do
    conn
    |> put_status(status)
    |> json(%{
      success: true,
      message: message
    })
  end

  @doc """
  Sends a successful response with pagination metadata.

  ## Parameters
    - conn: The connection struct
    - data: The paginated data
    - pagination: Pagination metadata (page, per_page, total, etc.)
    - message: Optional success message
    - status: HTTP status code (default: 200)

  ## Examples

      Response.paginated(conn, users, %{page: 1, per_page: 20, total: 100})
      Response.paginated(conn, posts, pagination_meta, "Posts retrieved")
  """
  def paginated(conn, data, pagination, message \\ nil, status \\ 200) do
    response =
      if message do
        %{
          success: true,
          message: message,
          data: data,
          pagination: pagination
        }
      else
        %{
          success: true,
          data: data,
          pagination: pagination
        }
      end

    conn
    |> put_status(status)
    |> json(response)
  end

  @doc """
  Sends an error response.

  ## Parameters
    - conn: The connection struct
    - code: Error code (atom or string)
    - message: Error message
    - details: Optional error details (map)
    - status: HTTP status code (default: determined from code)

  ## Examples

      Response.error(conn, :not_found, "User not found")
      Response.error(conn, :validation_error, "Invalid input", %{email: ["is required"]})
      Response.error(conn, :unauthorized, "Invalid credentials", 401)
  """
  def error(conn, code, message, details \\ nil, status \\ nil) do
    status = status || status_from_code(code)
    code_string = if is_atom(code), do: Atom.to_string(code), else: code

    error_response =
      if details do
        %{
          code: code_string,
          message: message,
          details: details
        }
      else
        %{
          code: code_string,
          message: message
        }
      end

    conn
    |> put_status(status)
    |> json(%{
      success: false,
      error: error_response
    })
  end

  @doc """
  Sends an error response from an Ecto changeset.

  ## Parameters
    - conn: The connection struct
    - changeset: Ecto.Changeset with errors
    - message: Optional custom error message (default: "Validation failed")
    - status: HTTP status code (default: 422)

  ## Examples

      Response.changeset_error(conn, changeset)
      Response.changeset_error(conn, changeset, "Invalid user data")
  """
  def changeset_error(conn, changeset, message \\ "Validation failed", status \\ 422) do
    details = translate_changeset_errors(changeset)

    conn
    |> put_status(status)
    |> json(%{
      success: false,
      error: %{
        code: "validation_error",
        message: message,
        details: details
      }
    })
  end

  @doc """
  Sends a rate limit error response with retry_after information.

  ## Parameters
    - conn: The connection struct
    - retry_after: Seconds until retry is allowed
    - message: Optional custom message

  ## Examples

      Response.rate_limit(conn, 3600)
      Response.rate_limit(conn, 60, "Too many login attempts")
  """
  def rate_limit(conn, retry_after, message \\ "Too many requests. Please try again later") do
    conn
    |> put_status(429)
    |> json(%{
      success: false,
      error: %{
        code: "rate_limit_exceeded",
        message: message,
        details: %{retry_after: retry_after}
      }
    })
  end

  # Private Functions

  # Map error codes to HTTP status codes
  defp status_from_code(code) when is_atom(code) do
    case code do
      # 400 Bad Request
      :bad_request -> 400
      :invalid_input -> 400
      :invalid_otp -> 400
      :expired_otp -> 400
      :invalid_token -> 400
      :expired_token -> 400
      # 401 Unauthorized
      :unauthorized -> 401
      :invalid_credentials -> 401
      :authentication_required -> 401
      :session_expired -> 401
      :session_not_found -> 401
      # 403 Forbidden
      :forbidden -> 403
      :email_not_verified -> 403
      :account_locked -> 403
      :otp_attempts_exceeded -> 403
      :insufficient_permissions -> 403
      # 404 Not Found
      :not_found -> 404
      :user_not_found -> 404
      :resource_not_found -> 404
      # 409 Conflict
      :conflict -> 409
      :email_already_exists -> 409
      :duplicate_resource -> 409
      # 422 Unprocessable Entity
      :validation_error -> 422
      :unprocessable_entity -> 422
      # 429 Too Many Requests
      :rate_limit_exceeded -> 429
      # 500 Internal Server Error
      :internal_server_error -> 500
      # 503 Service Unavailable
      :service_unavailable -> 503
      # Default to 400
      _ -> 400
    end
  end

  defp status_from_code(_code), do: 400

  # Translate Ecto changeset errors to a map
  defp translate_changeset_errors(changeset) do
    Ecto.Changeset.traverse_errors(changeset, fn {msg, opts} ->
      Regex.replace(~r"%{(\w+)}", msg, fn _, key ->
        opts |> Keyword.get(String.to_existing_atom(key), key) |> to_string()
      end)
    end)
  end
end
