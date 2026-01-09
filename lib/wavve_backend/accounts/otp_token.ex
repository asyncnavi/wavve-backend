defmodule WavveBackend.Accounts.OtpToken do
  use Ecto.Schema

  @primary_key {:id, :binary_id, autogenerate: true}
  @foreign_key_type :binary_id

  schema "otp_tokens" do
    field :email, :string
    field :code_hash, :string
    field :expires_at, :utc_datetime
    field :attempts, :integer, default: 0
    field :verified_at, :utc_datetime

    # login | email_verification
    field :purpose, :string

    belongs_to :university, WavveBackend.Universities.University

    timestamps()
  end
end
