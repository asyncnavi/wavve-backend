defmodule WavveBackend.Repo.Migrations.CreateUniversities do
  use Ecto.Migration

  def change do
    create table(:universities, primary_key: false) do
      add :id, :binary_id, primary_key: true
      add :name, :string, null: false
      add :status, :string, null: false, default: "pending"

      timestamps()
    end

    create index(:universities, [:status])
    create index(:universities, [:name])
  end
end
