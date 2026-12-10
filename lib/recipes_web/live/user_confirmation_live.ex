defmodule RecipesWeb.UserConfirmationLive do
  use RecipesWeb, :live_view

  alias Recipes.Accounts

  def render(%{live_action: :edit} = assigns) do
    ~H"""
    <Layouts.app flash={@flash} current_user={@current_user}>
      <div class="mx-auto max-w-sm rounded-xl border border-primary/25 bg-base-200/90 p-6 sm:p-8 shadow-xl mt-6">
        <.header class="text-center">Confirm Account</.header>

        <.form for={@form} id="confirmation_form" phx-submit="confirm_account" class="mt-4">
          <input type="hidden" name={@form[:token].name} value={@form[:token].value} />
          <.button phx-disable-with="Confirming..." class="btn btn-primary w-full font-semibold">
            Confirm my account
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

  def mount(%{"token" => token}, _session, socket) do
    form = to_form(%{"token" => token}, as: "user")
    {:ok, assign(socket, form: form), temporary_assigns: [form: nil]}
  end

  # Do not log in the user after confirmation to avoid a
  # leaked token giving the user access to the account.
  def handle_event("confirm_account", %{"user" => %{"token" => token}}, socket) do
    case Accounts.confirm_user(token) do
      {:ok, _} ->
        {:noreply,
         socket
         |> put_flash(:info, "User confirmed successfully.")
         |> redirect(to: ~p"/")}

      :error ->
        # If there is a current user and the account was already confirmed,
        # then odds are that the confirmation link was already visited, either
        # by some automation or by the user themselves, so we redirect without
        # a warning message.
        case socket.assigns do
          %{current_user: %{confirmed_at: confirmed_at}} when not is_nil(confirmed_at) ->
            {:noreply, redirect(socket, to: ~p"/")}

          %{} ->
            {:noreply,
             socket
             |> put_flash(:error, "User confirmation link is invalid or it has expired.")
             |> redirect(to: ~p"/")}
        end
    end
  end
end
