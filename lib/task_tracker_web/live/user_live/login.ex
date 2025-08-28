defmodule TaskTrackerWeb.UserLive.Login do
  use TaskTrackerWeb, :live_view

  alias TaskTracker.Accounts
  alias TaskTrackerWeb.CoreComponents, as: CC  # ⬅️ clave

  @impl true
  def mount(_params, _session, socket) do
    token_form = to_form(%{}, as: :user)
    login_form = to_form(%{}, as: :user)

    {:ok,
     socket
     |> assign(:login_with_token_form, token_form)
     |> assign(:login_form, login_form)}
  end

  @impl true
  def handle_event("send_magic_link", %{"user" => %{"email" => email}}, socket) do
    # Si no tienes esta función, puedes comentar estas dos líneas:
      if user = Accounts.get_user_by_email(email) do
        _ = Accounts.deliver_login_instructions(user, &url(~p"/users/log-in/#{&1}"))
      end
      {:noreply, put_flash(socket, :info,
      "Si tu correo está registrado, te enviamos un enlace de acceso.")
    }
  end

@impl true
def render(assigns) do
  ~H"""
  <div class="min-h-screen bg-zinc-50 flex items-center justify-center px-4">
    <div class="w-full max-w-md rounded-xl border bg-white p-6 shadow-sm">
      <h1 class="mb-1 text-center text-xl font-semibold text-zinc-900">
        Inicia sesión
      </h1>
      <p class="mb-6 text-center text-sm text-zinc-600">
        ¿No tienes cuenta?
        <.link navigate={~p"/users/register"} class="font-medium underline">Regístrate</.link>
      </p>

      <div class="mb-4 rounded-md bg-zinc-50 p-3 text-xs text-zinc-600">
        Estás usando el adaptador de correo local.
        Visita <.link navigate={~p"/dev/mailbox"} class="font-medium underline">la página de buzón</.link>.
      </div>

      <!-- Form 1: enlace mágico -->
      <CC.simple_form
        for={@login_with_token_form}
        id="token_form"
        phx-submit="send_magic_link"
        :let={f}
      >
        <CC.input field={f[:email]} type="email" label="Correo electrónico" />

        <:actions>
          <CC.button class="w-full">Enviar enlace mágico</CC.button>
        </:actions>
      </CC.simple_form>

      <div class="my-6 flex items-center gap-4 text-xs text-zinc-500">
        <div class="h-px flex-1 bg-zinc-200"></div>o<div class="h-px flex-1 bg-zinc-200"></div>
      </div>

      <!-- Form 2: usuario/contraseña -->
      <CC.simple_form
        for={@login_form}
        id="login_form"
        action={~p"/users/log-in"}
        method="post"
        :let={f}
      >
        <CC.input field={f[:email]} type="email" label="Correo electrónico" />
        <CC.input field={f[:password]} type="password" label="Contraseña" />

        <:actions>
          <div class="flex items-center justify-between w-full">
            <label class="flex items-center gap-2 text-sm text-zinc-600">
              <input type="checkbox" name="user[remember_me]" class="rounded border-zinc-300" />
              Mantener la sesión iniciada
            </label>
            <CC.button class="px-4">Entrar</CC.button>
          </div>
        </:actions>
      </CC.simple_form>
    </div>
  </div>
  """
end


end
