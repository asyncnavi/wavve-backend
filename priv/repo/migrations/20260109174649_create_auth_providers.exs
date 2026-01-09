defmodule WavveBackend.Repo.Migrations.CreateAuthProviders do
  use Ecto.Migration

  def change do
    create table(:auth_providers, primary_key: false) do
      add :id, :binary_id, primary_key: true
      add :provider, :string, null: false
      add :provider_uuid, :string, null: false

      add :user_id, references(:users, type: :binary_id, on_delete: :delete_all), null: false

      timestamps()
    end

    create index(:auth_providers, [:user_id])
    create index(:auth_providers, [:provider])
    create unique_index(:auth_providers, [:provider, :provider_uuid])
  end
end
