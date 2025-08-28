defmodule TaskTrackerWeb.TaskLive.Index do
  use TaskTrackerWeb, :live_view

  alias TaskTracker.Tasks
  alias TaskTracker.Tasks.Task

  @impl true
  def mount(_params, _session, socket) do
    # LiveView se monta con el usuario ya autenticado (por tu live_session).
    # Usamos streams para listas: eficientes y con animaciones si quisieras.
    {:ok,
     socket
     |> assign(:page_title, "My Tasks")
     |> assign(:query, "") # para un buscador rápido
     |> stream(:tasks, Tasks.list_tasks(socket.assigns.current_scope))}
  end

  @impl true
  def handle_params(_params, _uri, socket), do: {:noreply, socket}

  @impl true
  def render(assigns) do
    ~H"""
    <div class="mx-auto max-w-5xl p-6 space-y-6">
      <div class="flex items-center justify-between">
        <h1 class="text-2xl font-semibold">Tasks</h1>

        <div class="flex gap-2">
          <!-- Buscador local (cliente) sobre la lista ya cargada) -->
          <form phx-change="filter" class="relative">
            <input
              type="text"
              name="q"
              value={@query}
              placeholder="Search…"
              class="input input-bordered w-64"
            />
          </form>

          <.link
            navigate={~p"/tasks/new"}
            class="btn btn-primary"
          >
            + New Task
          </.link>
        </div>
      </div>

      <!-- Tabla simple con Tailwind; cada fila es un <li> del stream -->
      <div class="overflow-hidden rounded-lg border">
        <table class="min-w-full divide-y">
          <thead class="bg-neutral-50">
            <tr>
              <th class="px-4 py-3 text-left text-sm font-medium">Title</th>
              <th class="px-4 py-3 text-left text-sm font-medium">Status</th>
              <th class="px-4 py-3 text-left text-sm font-medium">Owner</th>
              <th class="px-4 py-3 text-left text-sm font-medium">Assigned</th>
              <th class="px-4 py-3"></th>
            </tr>
          </thead>
          <tbody class="divide-y">
            <%= for {id, task} <- @streams.tasks do %>
              <tr id={id} class="hover:bg-neutral-50">
                <td class="px-4 py-3">
                  <.link navigate={~p"/tasks/#{task}"} class="font-medium hover:underline">
                    <%= task.title %>
                  </.link>
                </td>
                <td class="px-4 py-3">
                  <span class={status_badge(task.status)}><%= task.status %></span>
                </td>
                <td class="px-4 py-3 text-sm text-neutral-700">
                  <%= task.user && task.user.email %>
                </td>
                <td class="px-4 py-3 text-sm text-neutral-700">
                  <%= task.assigned_to && task.assigned_to.email || "—" %>
                </td>
                <td class="px-4 py-3 text-right">
                  <div class="inline-flex gap-2">
                    <.link
                      navigate={~p"/tasks/#{task}/edit"}
                      class="btn btn-sm"
                    >Edit</.link>

                    <button
                      phx-click="delete"
                      phx-value-id={task.id}
                      data-confirm="Delete this task?"
                      class="btn btn-sm btn-error"
                    >Delete</button>
                  </div>
                </td>
              </tr>
            <% end %>
          </tbody>
        </table>
      </div>
    </div>
    """
  end

  @impl true
  def handle_event("filter", %{"q" => q}, socket) do
    # Filtrado en memoria para no complicar: si luego quieres server-side,
    # haz un query en Tasks.list_tasks/1 con LIKE.
    tasks =
      Tasks.list_tasks(socket.assigns.current_scope)
      |> Enum.filter(fn t ->
        q == "" ||
          String.contains?(String.downcase(t.title || ""), String.downcase(q)) ||
          String.contains?(String.downcase(t.status || ""), String.downcase(q))
      end)

    {:noreply,
     socket
     |> assign(:query, q)
     |> stream(:tasks, tasks, reset: true)}
  end

  @impl true
  def handle_event("delete", %{"id" => id}, socket) do
    task = Tasks.get_task!(socket.assigns.current_scope, id)
    {:ok, _} = Tasks.delete_task(socket.assigns.current_scope, task)

    # Eliminación reactiva en el stream
    {:noreply, stream_delete(socket, :tasks, task)}
  end

  # --- Helpers de UI ---

  # Genera clases para status (mini badge)
  defp status_badge(status) do
    base = "inline-flex items-center rounded-full px-2 py-0.5 text-xs font-medium"
    case String.downcase(to_string(status || "")) do
      "new"       -> base <> " bg-blue-100 text-blue-800"
      "in progress" -> base <> " bg-amber-100 text-amber-800"
      "blocked"   -> base <> " bg-rose-100 text-rose-800"
      "done"      -> base <> " bg-emerald-100 text-emerald-800"
      _           -> base <> " bg-neutral-100 text-neutral-700"
    end
  end
end
