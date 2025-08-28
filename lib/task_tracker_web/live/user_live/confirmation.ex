defmodule TaskTrackerWeb.UserLive.Confirmation do
  use TaskTrackerWeb, :live_view
  alias TaskTrackerWeb.CoreComponents, as: CC
  alias TaskTracker.Accounts

@impl true
  def render(assigns) do
    ~H"""
    <div class="min-h-screen bg-zinc-50 flex items-center justify-center px-4">
      <div class="w-full max-w-md rounded-xl border bg-white p-6 shadow-sm space-y-4">
        <h1 class="text-center text-xl font-semibold">Confirmar acceso</h1>
        <p class="text-sm text-zinc-600">
          Da clic en continuar para terminar tu acceso.
        </p>

        <CC.simple_form for={@form} action={~p"/users/log-in"} method="post" :let={f}>
          <!-- Campo oculto con el token -->
          <input type="hidden" name="user[token]" value={f[:token].value} />
          <:actions>
            <CC.button class="w-full">Continuar</CC.button>
          </:actions>
        </CC.simple_form>
      </div>
    </div>
    """
  end

  @impl true
  def mount(%{"token" => token}, _session, socket) do
    # el form necesita el token dentro del parámetro "user[token]"
    form = to_form(%{"token" => token}, as: :user)
    {:ok, assign(socket, :form, form)}
  end

  @impl true
  def handle_event("submit", %{"user" => params}, socket) do
    {:noreply, assign(socket, form: to_form(params, as: "user"), trigger_submit: true)}
  end
end
