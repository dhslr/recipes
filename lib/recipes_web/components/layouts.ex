defmodule RecipesWeb.Layouts do
  @moduledoc """
  This module holds layouts and related functionality
  used by your application.
  """
  use RecipesWeb, :html

  @doc """
  Renders your app layout.

  This function is typically invoked from every template,
  and it often contains your application menu, sidebar,
  or similar.

  ## Examples

      <Layouts.app flash={@flash}>
        <h1>Content</h1>
      </Layouts.app>

  """
  attr :flash, :map, required: true, doc: "the map of flash messages"
  attr :current_user, :map, default: nil, doc: "the current user"

  attr :current_scope, :map,
    default: nil,
    doc: "the current [scope](https://hexdocs.pm/phoenix/scopes.html)"

  slot :inner_block, required: true

  def app(assigns) do
    ~H"""
    <header class="sticky top-0 z-30 border-b border-primary/25 bg-base-200/85 backdrop-blur-md">
      <nav class="mx-auto flex max-w-6xl items-center justify-between gap-4 px-4 py-3 sm:px-6 lg:px-8">
        <div class="flex items-center gap-3">
          <.link
            href={if(@current_user, do: ~p"/recipes", else: ~p"/")}
            class="group flex items-center gap-3"
          >
            <img
              src={~p"/images/ramen.png"}
              alt="Recipes"
              class="size-9 rounded-lg object-cover ring-1 ring-primary/50 transition-all group-hover:ring-2 group-hover:ring-primary group-hover:shadow-[0_0_12px_rgba(255,107,26,0.45)]"
            />
            <span class="font-mono text-base font-bold tracking-wider uppercase text-base-content group-hover:text-primary transition-colors">
              Recipes
            </span>
          </.link>
          <span class="hidden sm:inline-flex items-center rounded border border-primary/35 bg-primary/10 px-2 py-0.5 font-mono text-[0.7rem] font-semibold text-primary">
            v{Application.spec(:recipes, :vsn)}
          </span>
        </div>

        <ul class="flex items-center gap-3 sm:gap-4 text-[0.8125rem] leading-6">
          <%= if @current_user do %>
            <li class="hidden md:block font-mono text-xs text-base-content/70">
              {@current_user.email}
            </li>
            <li>
              <.link
                href={~p"/recipes"}
                class="font-semibold text-base-content/90 hover:text-primary transition-colors"
              >
                Recipes
              </.link>
            </li>
            <li>
              <.link
                href={~p"/users/settings"}
                class="font-semibold text-base-content/90 hover:text-primary transition-colors"
              >
                Settings
              </.link>
            </li>
            <li>
              <.link
                href={~p"/users/log_out"}
                method="delete"
                class="font-semibold text-base-content/90 hover:text-primary transition-colors"
              >
                Log out
              </.link>
            </li>
          <% else %>
            <li>
              <.link
                href={~p"/users/register"}
                class="font-semibold text-base-content/90 hover:text-primary transition-colors"
              >
                Register
              </.link>
            </li>
            <li>
              <.link
                href={~p"/users/log_in"}
                class="rounded-md border border-primary/50 bg-primary/15 px-3 py-1 font-semibold text-primary hover:bg-primary hover:text-primary-content transition-all"
              >
                Log in
              </.link>
            </li>
          <% end %>
          <li>
            <.theme_toggle />
          </li>
        </ul>
      </nav>
    </header>
    <main class="px-4 py-8 sm:px-6 lg:px-8">
      {render_slot(@inner_block)}
    </main>

    <.flash_group flash={@flash} />
    """
  end

  @doc """
  Shows the flash group with standard titles and content.

  ## Examples

      <.flash_group flash={@flash} />
  """
  attr :flash, :map, required: true, doc: "the map of flash messages"
  attr :id, :string, default: "flash-group", doc: "the optional id of flash container"

  def flash_group(assigns) do
    ~H"""
    <div id={@id} aria-live="polite">
      <.flash kind={:info} flash={@flash} />
      <.flash kind={:error} flash={@flash} />

      <.flash
        id="client-error"
        kind={:error}
        title={gettext("We can't find the internet")}
        phx-disconnected={show(".phx-client-error #client-error") |> JS.remove_attribute("hidden")}
        phx-connected={hide("#client-error") |> JS.set_attribute({"hidden", ""})}
        hidden
      >
        {gettext("Attempting to reconnect")}
        <.icon name="hero-arrow-path" class="ml-1 size-3 motion-safe:animate-spin" />
      </.flash>

      <.flash
        id="server-error"
        kind={:error}
        title={gettext("Something went wrong!")}
        phx-disconnected={show(".phx-server-error #server-error") |> JS.remove_attribute("hidden")}
        phx-connected={hide("#server-error") |> JS.set_attribute({"hidden", ""})}
        hidden
      >
        {gettext("Attempting to reconnect")}
        <.icon name="hero-arrow-path" class="ml-1 size-3 motion-safe:animate-spin" />
      </.flash>
    </div>
    """
  end

  @doc """
  Provides dark vs light theme toggle based on themes defined in app.css.

  See <head> in root.html.heex which applies the theme before page load.
  """
  def theme_toggle(assigns) do
    ~H"""
    <div class="card relative flex flex-row items-center border border-primary/30 bg-base-300 rounded-full">
      <div class="absolute w-1/3 h-full rounded-full border border-primary/50 bg-primary/20 left-0 [[data-theme=light]_&]:left-1/3 [[data-theme=dark]_&]:left-2/3 transition-[left]" />

      <button
        class="flex p-1.5 cursor-pointer w-1/3 text-base-content/80 hover:text-primary"
        phx-click={JS.dispatch("phx:set-theme")}
        data-phx-theme="system"
        title="System theme"
      >
        <.icon name="hero-computer-desktop-micro" class="size-3.5" />
      </button>

      <button
        class="flex p-1.5 cursor-pointer w-1/3 text-base-content/80 hover:text-primary"
        phx-click={JS.dispatch("phx:set-theme")}
        data-phx-theme="light"
        title="Light theme"
      >
        <.icon name="hero-sun-micro" class="size-3.5" />
      </button>

      <button
        class="flex p-1.5 cursor-pointer w-1/3 text-base-content/80 hover:text-primary"
        phx-click={JS.dispatch("phx:set-theme")}
        data-phx-theme="dark"
        title="Cyberpunk Dark theme"
      >
        <.icon name="hero-moon-micro" class="size-3.5" />
      </button>
    </div>
    """
  end

  # Embed all files in layouts/* within this module.
  # The default root.html.heex file contains the HTML
  # skeleton of your application, namely HTML headers
  # and other static content.
  embed_templates "layouts/*"
end
