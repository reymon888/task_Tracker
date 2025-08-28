defmodule TaskTrackerWeb.TaskLive.Form do
  use TaskTrackerWeb, :live_view

  alias TaskTrackerWeb.CoreComponents, as: CC
  alias TaskTracker.Tasks
  alias TaskTracker.Tasks.Task
  alias TaskTracker.Accounts

  @impl true
  def mount(params, _session, socket) do
    # Cargamos usuarios una sola vez para los selects
    users = Accounts.list_users()

    {:ok,
     socket
     |> assign(:users, users)
     |> assign(:return_to, return_to(params["return_to"]))
     # apply_action prepara @task y @form dependiendo si es :new o :edit
     |> apply_action(socket.assigns.live_action, params)}
  end

  # Cuando LiveView recibe nuevas assigns desde el padre (no lo usamos acá).
  @impl true
  def update(%{task: task} = assigns, socket) do
    users = socket.assigns[:users] || Accounts.list_users()

    {:ok,
     socket
     |> assign(assigns |> Map.put(:task, task))
     |> assign(:users, users)}
  end

  @impl true
  def render(assigns) do
    ~H"""
    <div class="mx-auto max-w-2xl p-6 space-y-6">
      <h2 class="text-xl font-semibold">
        <%= @page_title || "Task" %>
      </h2>

      <CC.simple_form for={@form} id="task-form" phx-change="validate" phx-submit="save" class="space-y-4">
        <div class="grid grid-cols-1 md:grid-cols-2 gap-4">
          <CC.input field={@form[:title]} type="text" label="Title" />
          <CC.input field={@form[:status]} type="text" label="Status" />
        </div>

        <CC.input field={@form[:description]} type="textarea" label="Description" />

        <div class="grid grid-cols-1 md:grid-cols-2 gap-4">
          <!-- Owner (user_id) -->
          <CC.input
            field={@form[:user_id]}
            type="select"
            options={for u <- @users, do: {u.email, u.id}}
            prompt="Select owner"
            label="Owner"
          />

          <!-- Assigned to (assigned_to_id) -->
          <CC.input
            field={@form[:assigned_to_id]}
            type="select"
            options={for u <- @users, do: {u.email, u.id}}
            prompt="Unassigned"
            label="Assigned to"
          />
        </div>

        <:actions>
          <CC.button class="btn btn-primary">Save Task</CC.button>
          <.link navigate={return_path(@current_scope, "index", nil)} class="btn">Cancel</.link>
        </:actions>
      </CC.simple_form>
    </div>
    """
  end

  @impl true
  def handle_event("validate", %{"task" => task_params}, socket) do
    # changeset en modo :validate para errores en vivo
    changeset =
      Tasks.change_task(socket.assigns.current_scope, socket.assigns.task, task_params)

    {:noreply, assign(socket, form: to_form(changeset, action: :validate))}
  end

  @impl true
  def handle_event("save", %{"task" => task_params}, socket) do
    save_task(socket, socket.assigns.live_action, task_params)
  end

  # --- flujo save ---

  defp save_task(socket, :edit, task_params) do
    case Tasks.update_task(socket.assigns.current_scope, socket.assigns.task, task_params) do
      {:ok, task} ->
        {:noreply,
         socket
         |> put_flash(:info, "Task updated")
         |> push_navigate(to: return_path(socket.assigns.current_scope, socket.assigns.return_to, task))}

      {:error, %Ecto.Changeset{} = changeset} ->
        {:noreply, assign(socket, form: to_form(changeset))}
    end
  end

  defp save_task(socket, :new, task_params) do
    case Tasks.create_task(socket.assigns.current_scope, task_params) do
      {:ok, task} ->
        {:noreply,
         socket
         |> put_flash(:info, "Task created")
         |> push_navigate(to: return_path(socket.assigns.current_scope, socket.assigns.return_to, task))}

      {:error, %Ecto.Changeset{} = changeset} ->
        {:noreply, assign(socket, form: to_form(changeset))}
    end
  end

  # --- helpers de navegación ---

  defp return_to("show"), do: "show"
  defp return_to(_), do: "index"

  defp apply_action(socket, :edit, %{"id" => id}) do
    task = Tasks.get_task!(socket.assigns.current_scope, id)

    socket
    |> assign(:page_title, "Edit Task")
    |> assign(:task, task)
    |> assign(:form, to_form(Tasks.change_task(socket.assigns.current_scope, task)))
  end

  defp apply_action(socket, :new, _params) do
    # Preasignamos el owner con el usuario logueado
    task = %Task{user_id: socket.assigns.current_scope.user.id}

    socket
    |> assign(:page_title, "New Task")
    |> assign(:task, task)
    |> assign(:form, to_form(Tasks.change_task(socket.assigns.current_scope, task)))
  end

  defp return_path(_scope, "index", _task), do: ~p"/tasks"
  defp return_path(_scope, "show", task),  do: ~p"/tasks/#{task}"
end
