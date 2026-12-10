defmodule RecipesWeb.Hooks.AllowEctoSandbox do
  @moduledoc """
  Allow Ecto sandbox for Phoenix LiveView so that playwright can work with it.
  """

  @sandbox Application.compile_env(:recipes, :sandbox, false)

  if @sandbox do
    import Phoenix.LiveView
    import Phoenix.Component

    def on_mount(:default, _params, _session, socket) do
      socket =
        assign_new(socket, :phoenix_ecto_sandbox, fn ->
          if connected?(socket), do: get_connect_info(socket, :user_agent)
        end)

      metadata = socket.assigns.phoenix_ecto_sandbox
      Phoenix.Ecto.SQL.Sandbox.allow(metadata, @sandbox)
      {:cont, socket}
    end
  else
    def on_mount(:default, _params, _session, socket), do: {:cont, socket}
  end
end
