defmodule RecipesWeb.UserLoginLive do
  use RecipesWeb, :live_view

  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash} current_user={@current_user}>
      <div class="mx-auto max-w-sm rounded-xl border border-primary/25 bg-base-200/90 p-6 sm:p-8 shadow-xl mt-6">
        <.header class="text-center">
          Log in to account
          <:subtitle>
            Don't have an account?
            <.link
              navigate={~p"/users/register"}
              class="font-semibold text-primary hover:text-secondary hover:underline"
            >
              Sign up
            </.link>
            for an account now.
          </:subtitle>
        </.header>

        <.form
          for={@form}
          id="login_form"
          action={~p"/users/log_in"}
          phx-update="ignore"
          class="space-y-3 mt-2"
        >
          <.input field={@form[:email]} type="email" label="Email" required />
          <.input field={@form[:password]} type="password" label="Password" required />

          <div class="flex items-center justify-between gap-2 pb-2">
            <.input field={@form[:remember_me]} type="checkbox" label="Keep me logged in" />
            <.link
              href={~p"/users/reset_password"}
              class="text-sm font-semibold text-primary hover:text-secondary hover:underline mb-2"
            >
              Forgot your password?
            </.link>
          </div>
          <.button phx-disable-with="Logging in..." class="btn btn-primary w-full font-semibold">
            Log in <span aria-hidden="true">→</span>
          </.button>
        </.form>
      </div>
    </Layouts.app>
    """
  end

  def mount(_params, _session, socket) do
    email = Phoenix.Flash.get(socket.assigns.flash, :email)
    form = to_form(%{"email" => email}, as: "user")
    {:ok, assign(socket, form: form), temporary_assigns: [form: form]}
  end
end
