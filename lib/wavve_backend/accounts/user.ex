defmodule WavveBackend.Accounts.User do
  use Ecto.Schema

  @primary_key {:id, :binary_id, autogenerate: true}
  @foreign_key_type :binary_id

  schema "users" do
    field :email, :string
    field :role, :string
    field :verified_at, :utc_datetime, default: nil
    field :last_login_at, :utc_datetime

    belongs_to :university, WavveBackend.Universities.University

    has_many :sessions, WavveBackend.Accounts.Session
    has_many :auth_providers, WavveBackend.Accounts.AuthProvider

    timestamps()
  end
end
