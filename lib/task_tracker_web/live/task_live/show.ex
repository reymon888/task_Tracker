defmodule TaskTrackerWeb.TaskLive.Show do
  use TaskTrackerWeb, :live_view
  alias TaskTracker.Tasks

  @impl true
  def mount(_params, _session, socket), do: {:ok, socket}

  @impl true
  def handle_params(%{"id" => id}, _uri, socket) do
    task = Tasks.get_task!(socket.assigns.current_scope, id)

    {:noreply,
     socket
     |> assign(:page_title, "Task ##{task.id}")
     |> assign(:task, task)}
  end

  @impl true
  def render(assigns) do
    ~H"""
    <div class="mx-auto max-w-3xl p-6 space-y-6">
      <div class="flex items-center justify-between">
        <h2 class="text-xl font-semibold"><%= @task.title %></h2>

        <div class="flex gap-2">
          <.link navigate={~p"/tasks/#{@task}/edit"} class="btn">Edit</.link>
          <.link navigate={~p"/tasks"} class="btn btn-ghost">Back</.link>
        </div>
      </div>

      <div class="rounded-lg border p-4 space-y-3">
        <div class="text-sm text-neutral-700">
          <span class="font-medium">Status:</span>
          <span class="ml-2"><%= @task.status %></span>
        </div>
        <div class="text-sm text-neutral-700">
          <span class="font-medium">Owner:</span>
          <span class="ml-2"><%= @task.user && @task.user.email %></span>
        </div>
        <div class="text-sm text-neutral-700">
          <span class="font-medium">Assigned to:</span>
          <span class="ml-2"><%= @task.assigned_to && @task.assigned_to.email || "—" %></span>
        </div>
        <div class="pt-3 border-t">
          <p class="whitespace-pre-wrap text-neutral-800"><%= @task.description %></p>
        </div>
      </div>
    </div>
    """
  end
end
