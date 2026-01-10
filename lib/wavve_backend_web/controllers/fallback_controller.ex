defmodule WavveBackendWeb.FallbackController do
  @moduledoc """
  Translates controller action results into valid `Plug.Conn` responses.

  See `Phoenix.Controller.action_fallback/1` for more details.

  This controller handles common error cases and ensures all responses
  follow the standardized format:
  {
    success: false,
    error: {
      code: string,
      message: string,
      details: map (optional)
    }
  }
  """
  use WavveBackendWeb, :controller

  # This clause handles errors returned by Ecto's insert/update/delete.
  def call(conn, {:error, %Ecto.Changeset{} = changeset}) do
    conn
    |> put_status(:unprocessable_entity)
    |> put_view(json: WavveBackendWeb.ErrorJSON)
    |> render("error.json", changeset: changeset)
  end

  # This clause is an example of how to handle resources that cannot be found.
  def call(conn, {:error, :not_found}) do
    conn
    |> put_status(:not_found)
    |> put_view(json: WavveBackendWeb.ErrorJSON)
    |> render("404.json", %{})
  end

  # Handle unauthorized errors
  def call(conn, {:error, :unauthorized}) do
    conn
    |> put_status(:unauthorized)
    |> put_view(json: WavveBackendWeb.ErrorJSON)
    |> render("401.json", %{})
  end

  # Handle forbidden errors
  def call(conn, {:error, :forbidden}) do
    conn
    |> put_status(:forbidden)
    |> put_view(json: WavveBackendWeb.ErrorJSON)
    |> render("403.json", %{})
  end

  # Handle conflict errors (e.g., duplicate email)
  def call(conn, {:error, :conflict}) do
    conn
    |> put_status(:conflict)
    |> put_view(json: WavveBackendWeb.ErrorJSON)
    |> render("409.json", %{})
  end

  # Handle conflict with custom message
  def call(conn, {:error, :conflict, message}) do
    conn
    |> put_status(:conflict)
    |> put_view(json: WavveBackendWeb.ErrorJSON)
    |> render("error.json", %{code: "conflict", message: message})
  end

  # Handle rate limiting
  def call(conn, {:error, :rate_limit_exceeded, retry_after}) do
    conn
    |> put_status(:too_many_requests)
    |> put_view(json: WavveBackendWeb.ErrorJSON)
    |> render("429.json", %{retry_after: retry_after})
  end

  def call(conn, {:error, :rate_limit_exceeded}) do
    conn
    |> put_status(:too_many_requests)
    |> put_view(json: WavveBackendWeb.ErrorJSON)
    |> render("429.json", %{})
  end

  # Handle custom error with code and message
  def call(conn, {:error, code, message}) when is_atom(code) and is_binary(message) do
    status = http_status_from_error_code(code)

    conn
    |> put_status(status)
    |> put_view(json: WavveBackendWeb.ErrorJSON)
    |> render("error.json", %{code: Atom.to_string(code), message: message})
  end

  # Handle custom error with code, message, and details
  def call(conn, {:error, code, message, details})
      when is_atom(code) and is_binary(message) and is_map(details) do
    status = http_status_from_error_code(code)

    conn
    |> put_status(status)
    |> put_view(json: WavveBackendWeb.ErrorJSON)
    |> render("error.json", %{code: Atom.to_string(code), message: message, details: details})
  end

  # Handle simple error messages
  def call(conn, {:error, message}) when is_binary(message) do
    conn
    |> put_status(:bad_request)
    |> put_view(json: WavveBackendWeb.ErrorJSON)
    |> render("error.json", %{error: message})
  end

  # Handle generic errors
  def call(conn, {:error, reason}) do
    conn
    |> put_status(:internal_server_error)
    |> put_view(json: WavveBackendWeb.ErrorJSON)
    |> render("500.json", %{})
  end

  # Map error codes to HTTP status codes
  defp http_status_from_error_code(code) do
    case code do
      :invalid_credentials -> :unauthorized
      :email_not_verified -> :forbidden
      :account_locked -> :forbidden
      :invalid_otp -> :bad_request
      :expired_otp -> :bad_request
      :otp_attempts_exceeded -> :forbidden
      :invalid_token -> :unauthorized
      :expired_token -> :unauthorized
      :session_not_found -> :unauthorized
      :user_not_found -> :not_found
      :email_already_exists -> :conflict
      :validation_error -> :unprocessable_entity
      _ -> :bad_request
    end
  end
end
