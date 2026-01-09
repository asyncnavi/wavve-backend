defmodule WavveBackend.Accounts.AuthProvider do
  use Ecto.Schema

  @primary_key {:id, :binary_id, autogenerate: true}
  @foreign_key_type :binary_id

  schema "auth_providers" do
    # google, microsoft etc.
    field :provider, :string
    field :provider_uuid, :string

    belongs_to :user, WavveBackend.Accounts.User
    timestamps()
  end
end
