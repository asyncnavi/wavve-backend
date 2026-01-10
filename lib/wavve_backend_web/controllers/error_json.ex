defmodule WavveBackendWeb.ErrorJSON do
  @moduledoc """
  This module renders errors in a standardized JSON format.
  All error responses follow the structure:
  {
    success: false,
    error: {
      code: string,
      message: string,
      details: map (optional)
    }
  }
  """

  # 400 Bad Request
  def render("400.json", _assigns) do
    %{
      success: false,
      error: %{
        code: "bad_request",
        message: "The request could not be understood or was missing required parameters"
      }
    }
  end

  # 401 Unauthorized
  def render("401.json", _assigns) do
    %{
      success: false,
      error: %{
        code: "unauthorized",
        message: "Authentication is required to access this resource"
      }
    }
  end

  # 403 Forbidden
  def render("403.json", _assigns) do
    %{
      success: false,
      error: %{
        code: "forbidden",
        message: "You do not have permission to access this resource"
      }
    }
  end

  # 404 Not Found
  def render("404.json", _assigns) do
    %{
      success: false,
      error: %{
        code: "not_found",
        message: "The requested resource was not found"
      }
    }
  end

  # 409 Conflict
  def render("409.json", _assigns) do
    %{
      success: false,
      error: %{
        code: "conflict",
        message: "The request conflicts with the current state of the resource"
      }
    }
  end

  # 422 Unprocessable Entity
  def render("422.json", _assigns) do
    %{
      success: false,
      error: %{
        code: "unprocessable_entity",
        message: "The request was well-formed but contains semantic errors"
      }
    }
  end

  # 429 Too Many Requests
  def render("429.json", %{retry_after: retry_after}) do
    %{
      success: false,
      error: %{
        code: "rate_limit_exceeded",
        message: "Too many requests. Please try again later",
        details: %{retry_after: retry_after}
      }
    }
  end

  def render("429.json", _assigns) do
    %{
      success: false,
      error: %{
        code: "rate_limit_exceeded",
        message: "Too many requests. Please try again later"
      }
    }
  end

  # 500 Internal Server Error
  def render("500.json", _assigns) do
    %{
      success: false,
      error: %{
        code: "internal_server_error",
        message: "An unexpected error occurred. Please try again later"
      }
    }
  end

  # 503 Service Unavailable
  def render("503.json", _assigns) do
    %{
      success: false,
      error: %{
        code: "service_unavailable",
        message: "The service is temporarily unavailable. Please try again later"
      }
    }
  end

  # Generic error with changeset
  def render("error.json", %{changeset: changeset}) do
    %{
      success: false,
      error: %{
        code: "validation_error",
        message: "Validation failed",
        details: translate_errors(changeset)
      }
    }
  end

  # Generic error with custom message
  def render("error.json", %{error: error}) when is_binary(error) do
    %{
      success: false,
      error: %{
        code: "error",
        message: error
      }
    }
  end

  # Generic error with code and message
  def render("error.json", %{code: code, message: message, details: details}) do
    %{
      success: false,
      error: %{
        code: code,
        message: message,
        details: details
      }
    }
  end

  def render("error.json", %{code: code, message: message}) do
    %{
      success: false,
      error: %{
        code: code,
        message: message
      }
    }
  end

  # Fallback for any other template
  def render(template, _assigns) do
    %{
      success: false,
      error: %{
        code: "error",
        message: Phoenix.Controller.status_message_from_template(template)
      }
    }
  end

  # Helper to translate Ecto changeset errors to a map
  defp translate_errors(changeset) do
    Ecto.Changeset.traverse_errors(changeset, fn {msg, opts} ->
      Regex.replace(~r"%{(\w+)}", msg, fn _, key ->
        opts |> Keyword.get(String.to_existing_atom(key), key) |> to_string()
      end)
    end)
  end
end
