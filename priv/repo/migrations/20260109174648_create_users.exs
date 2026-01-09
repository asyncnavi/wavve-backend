defmodule WavveBackend.Repo.Migrations.CreateUsers do
  use Ecto.Migration

  def change do
    create table(:users, primary_key: false) do
      add :id, :binary_id, primary_key: true
      add :email, :string, null: false
      add :role, :string, null: false, default: "student"
      add :verified_at, :utc_datetime
      add :last_login_at, :utc_datetime

      add :university_id, references(:universities, type: :binary_id, on_delete: :nilify_all)

      timestamps()
    end

    create unique_index(:users, [:email])
    create index(:users, [:university_id])
    create index(:users, [:role])
    create index(:users, [:verified_at])
  end
end
