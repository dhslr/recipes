defmodule RecipesWeb.UserConfirmationInstructionsLive do
  use RecipesWeb, :live_view

  alias Recipes.Accounts

  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash} current_user={@current_user}>
      <div class="mx-auto max-w-sm rounded-xl border border-primary/25 bg-base-200/90 p-6 sm:p-8 shadow-xl mt-6">
        <.header class="text-center">
          No confirmation instructions received?
          <:subtitle>We'll send a new confirmation link to your inbox</:subtitle>
        </.header>

        <.form
          for={@form}
          id="resend_confirmation_form"
          phx-submit="send_instructions"
          class="space-y-3 mt-2"
        >
          <.input field={@form[:email]} type="email" placeholder="Email" required />
          <.button phx-disable-with="Sending..." class="btn btn-primary w-full font-semibold">
            Resend confirmation instructions
          </.button>
        </.form>

        <p class="text-center text-sm mt-4 text-base-content/70">
          <.link href={~p"/users/register"} class="font-semibold text-primary hover:underline">
            Register
          </.link>
          |
          <.link href={~p"/users/log_in"} class="font-semibold text-primary hover:underline">
            Log in
          </.link>
        </p>
      </div>
    </Layouts.app>
    """
  end

  def mount(_params, _session, socket) do
    {:ok, assign(socket, form: to_form(%{}, as: "user"))}
  end

  def handle_event("send_instructions", %{"user" => %{"email" => email}}, socket) do
    if user = Accounts.get_user_by_email(email) do
      Accounts.deliver_user_confirmation_instructions(
        user,
        &url(~p"/users/confirm/#{&1}")
      )
    end

    info =
      "If your email is in our system and it has not been confirmed yet, you will receive an email with instructions shortly."

    {:noreply,
     socket
     |> put_flash(:info, info)
     |> redirect(to: ~p"/")}
  end
end
