defmodule WavveBackendWeb.ResponseJSON do
  @moduledoc """
  Helper module for rendering standardized success responses.
  All success responses follow the structure:
  {
    success: true,
    message: string (optional),
    data: any
  }
  """

  @doc """
  Renders a successful response with data.

  ## Examples

      iex> render("success.json", %{data: %{user: user}})
      %{success: true, data: %{user: user}}

      iex> render("success.json", %{data: %{user: user}, message: "User created"})
      %{success: true, message: "User created", data: %{user: user}}
  """
  def render("success.json", %{data: data, message: message}) do
    %{
      success: true,
      message: message,
      data: data
    }
  end

  def render("success.json", %{data: data}) do
    %{
      success: true,
      data: data
    }
  end

  def render("message.json", %{message: message}) do
    %{
      success: true,
      message: message
    }
  end

  def render("paginated.json", %{data: data, pagination: pagination, message: message}) do
    %{
      success: true,
      message: message,
      data: data,
      pagination: pagination
    }
  end

  def render("paginated.json", %{data: data, pagination: pagination}) do
    %{
      success: true,
      data: data,
      pagination: pagination
    }
  end

  @doc """
  Helper function to build a success response map.
  Can be used directly in controllers.

  ## Examples

      iex> success(%{user: user})
      %{success: true, data: %{user: user}}

      iex> success(%{user: user}, "User created successfully")
      %{success: true, message: "User created successfully", data: %{user: user}}
  """
  def success(data, message \\ nil) do
    base = %{success: true, data: data}

    if message do
      Map.put(base, :message, message)
    else
      base
    end
  end

  @doc """
  Helper function to build a success response with only a message.

  ## Examples

      iex> message("Operation completed")
      %{success: true, message: "Operation completed"}
  """
  def message(message) do
    %{
      success: true,
      message: message
    }
  end
end
