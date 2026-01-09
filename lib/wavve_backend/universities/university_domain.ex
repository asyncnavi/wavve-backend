defmodule WavveBackend.Universities.UniversityDomain do
  use Ecto.Schema

  @primary_key {:id, :binary_id, autogenerate: true}
  @foreign_key_type :binary_id

  schema "university_domains" do
    field :domain, :string
    # student | alumni | faculty | org
    field :type, :string

    belongs_to :university, WavveBackend.Universities.University

    timestamps()
  end
end
