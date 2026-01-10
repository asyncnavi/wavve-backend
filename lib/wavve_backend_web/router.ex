defmodule WavveBackendWeb.Router do
  use WavveBackendWeb, :router

  pipeline :api do
    plug :accepts, ["json"]
  end

  scope "/api/auth", WavveBackendWeb do
    pipe_through :api

    # Public authentication routes
    post "/signup", AuthController, :signup
    post "/verify-email", AuthController, :verify_email
    post "/resend-otp", AuthController, :resend_otp
    post "/login", AuthController, :login
    post "/refresh", AuthController, :refresh
  end

  # Authenticated routes (add authentication middleware later)
  scope "/api/auth", WavveBackendWeb do
    pipe_through :api
    # pipe_through :authenticated  # Add when auth middleware is ready

    get "/me", AuthController, :show
    post "/logout", AuthController, :logout
    get "/sessions", AuthController, :list_sessions
    post "/revoke-session/:id", AuthController, :revoke_session
    post "/revoke-all-sessions", AuthController, :revoke_all_sessions
  end

  scope "/api", WavveBackendWeb do
    pipe_through :api

    # Other API routes will go here
  end

  # Enable LiveDashboard and Swoosh mailbox preview in development
  if Application.compile_env(:wavve_backend, :dev_routes) do
    # If you want to use the LiveDashboard in production, you should put
    # it behind authentication and allow only admins to access it.
    # If your application does not have an admins-only section yet,
    # you can use Plug.BasicAuth to set up some basic authentication
    # as long as you are also using SSL (which you should anyway).
    import Phoenix.LiveDashboard.Router

    scope "/dev" do
      pipe_through [:fetch_session, :protect_from_forgery]

      live_dashboard "/dashboard", metrics: WavveBackendWeb.Telemetry
      forward "/mailbox", Plug.Swoosh.MailboxPreview
    end
  end
end
