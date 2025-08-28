defmodule TaskTracker.Tasks.Task do
  use Ecto.Schema
  import Ecto.Changeset

  schema "tasks" do
    field :title, :string
    field :description, :string
    field :status, :string

    # Estas lineas crean automaticamente :user_id y :assigned_to_id
    belongs_to :user, TaskTracker.Accounts.User
    belongs_to :assigned_to, TaskTracker.Accounts.User

    timestamps(type: :utc_datetime)
  end

  @doc false
  def changeset(task, attrs, _scope \\ nil) do
    task
    |> cast(attrs, [:title, :description, :status, :user_id, :assigned_to_id])
    |> validate_required([:title, :description, :status, :user_id])
    |> assoc_constraint(:user)
    |> foreign_key_constraint(:assigned_to_id)
  end
end
