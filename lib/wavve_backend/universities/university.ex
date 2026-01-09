defmodule WavveBackend.Universities.University do
  use Ecto.Schema

  @primary_key {:id, :binary_id, autogenerate: true}
  @foreign_key_type :binary_id

  schema "universities" do
    field :name, :string

    # active | disabled | pending
    field :status, :string

    timestamps()
  end
end
