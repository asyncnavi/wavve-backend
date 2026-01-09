defmodule WavveBackend.Repo.Migrations.CreateSessions do
  use Ecto.Migration

  def change do
    create table(:sessions, primary_key: false) do
      add :id, :binary_id, primary_key: true
      add :device_id, :string, null: false
      add :device_type, :string
      add :ip_address, :string
      add :user_agent, :text
      add :revoked_at, :utc_datetime
      add :last_used_at, :utc_datetime, null: false

      add :user_id, references(:users, type: :binary_id, on_delete: :delete_all), null: false

      timestamps()
    end

    create index(:sessions, [:user_id])
    create index(:sessions, [:device_id])
    create index(:sessions, [:revoked_at])
    create index(:sessions, [:last_used_at])
    create unique_index(:sessions, [:user_id, :device_id])
  end
end
