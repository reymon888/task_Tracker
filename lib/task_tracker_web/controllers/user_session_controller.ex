defmodule TaskTrackerWeb.UserSessionController do
  use TaskTrackerWeb, :controller

  alias TaskTracker.Accounts
  alias TaskTrackerWeb.UserAuth

  # GET /users/log-in/:token  (token desde URL del correo)
  def create(conn, %{"token" => token}) do
    create(conn, %{"user" => %{"token" => token}}, "Welcome back!")
  end

  # after confirmation
  def create(conn, %{"_action" => "confirmed"} = params) do
    create(conn, params, "User confirmed successfully.")
  end

  # fallback
  def create(conn, params) do
    create(conn, params, "Welcome back!")
  end

  ## --- PRIVADAS ---

  # 1) Email + password → login tradicional (PONER ARRIBA)
  defp create(conn, %{"user" => user_params = %{"email" => email, "password" => password}}, info) do
    if user = Accounts.get_user_by_email_and_password(email, password) do
      conn
      |> put_flash(:info, info)
      |> UserAuth.log_in_user(user, user_params)
    else
      conn
      |> put_flash(:error, "Invalid email or password")
      |> put_flash(:email, String.slice(email, 0, 160))
      |> redirect(to: ~p"/users/log-in")
    end
  end

  # 2) Magic link ya con token (desde el correo)
  defp create(conn, %{"user" => %{"token" => token}}, info) do
    case Accounts.login_user_by_magic_link(token) do
      {:ok, {user, tokens_to_disconnect}} ->
        UserAuth.disconnect_sessions(tokens_to_disconnect)

        conn
        |> put_flash(:info, info)
        |> UserAuth.log_in_user(user, %{})

      _ ->
        conn
        |> put_flash(:error, "El enlace es inválido o ha expirado.")
        |> redirect(to: ~p"/users/log-in")
    end
  end

  # 3) SOLO email → enviar enlace mágico (quedará al final)
  defp create(conn, %{"user" => %{"email" => email}}, _info) do
    if user = Accounts.get_user_by_email(email) do
      _ = Accounts.deliver_login_instructions(user, &url(~p"/users/log-in/#{&1}"))
    end

    conn
    |> put_flash(:info, "Si tu correo está registrado, te enviamos un enlace de acceso.")
    |> redirect(to: ~p"/users/log-in")
  end

  def update_password(conn, %{"user" => user_params}) do
    user = conn.assigns.current_scope.user
    true = Accounts.sudo_mode?(user)
    {:ok, {_user, expired_tokens}} = Accounts.update_user_password(user, user_params)
    UserAuth.disconnect_sessions(expired_tokens)

    conn
    |> put_session(:user_return_to, ~p"/users/settings")
    |> create(%{"user" => user_params}, "Password updated successfully!")
  end

  def delete(conn, _params) do
    conn
    |> TaskTrackerWeb.UserAuth.log_out_user()
    |> redirect(to: ~p"/users/log-in")
  end
end
