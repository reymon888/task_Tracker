defmodule TaskTrackerWeb.PageController do
  use TaskTrackerWeb, :controller

  def home(conn, _params) do
    # Si hay un usuario logueado (current_scope viene de tu UserAuth)
    if conn.assigns[:current_scope] do
      redirect(conn, to: ~p"/tasks")
    else
      redirect(conn, to: ~p"/users/log-in")
    end

  end
end
