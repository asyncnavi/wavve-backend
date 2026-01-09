defmodule WavveBackend.Repo.Migrations.CreateOtpTokens do
  use Ecto.Migration

  def change do
    create table(:otp_tokens, primary_key: false) do
      add :id, :binary_id, primary_key: true
      add :email, :string, null: false
      add :code_hash, :string, null: false
      add :expires_at, :utc_datetime, null: false
      add :attempts, :integer, default: 0, null: false
      add :verified_at, :utc_datetime
      add :purpose, :string, null: false

      add :university_id, references(:universities, type: :binary_id, on_delete: :delete_all)

      timestamps()
    end

    create index(:otp_tokens, [:email])
    create index(:otp_tokens, [:expires_at])
    create index(:otp_tokens, [:university_id])
    create index(:otp_tokens, [:purpose])
    create index(:otp_tokens, [:verified_at])
  end
end
