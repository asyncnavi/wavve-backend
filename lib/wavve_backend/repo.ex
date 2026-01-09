defmodule WavveBackend.Repo do
  use Ecto.Repo,
    otp_app: :wavve_backend,
    adapter: Ecto.Adapters.Postgres
end
