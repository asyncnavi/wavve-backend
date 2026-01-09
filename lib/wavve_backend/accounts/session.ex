defmodule WavveBackend.Accounts.Session do
  use Ecto.Schema

  @primary_key {:id, :binary_id, autogenerate: true}
  @foreign_key_type :binary_id

  schema "sessions" do
    field :device_id, :string
    field :device_type, :string
    field :ip_address, :string
    field :user_agent, :string
    field :revoked_at, :utc_datetime
    field :last_used_at, :utc_datetime

    belongs_to :user, WavveBackend.Accounts.User

    timestamps()
  end
end
