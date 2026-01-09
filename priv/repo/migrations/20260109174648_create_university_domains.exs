defmodule WavveBackend.Repo.Migrations.CreateUniversityDomains do
  use Ecto.Migration

  def change do
    create table(:university_domains, primary_key: false) do
      add :id, :binary_id, primary_key: true
      add :domain, :string, null: false
      add :type, :string, null: false

      add :university_id, references(:universities, type: :binary_id, on_delete: :delete_all),
        null: false

      timestamps()
    end

    create unique_index(:university_domains, [:domain])
    create index(:university_domains, [:university_id])
    create index(:university_domains, [:type])
  end
end
