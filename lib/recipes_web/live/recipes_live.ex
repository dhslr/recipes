defmodule RecipesWeb.RecipesLive do
  use RecipesWeb, :live_view

  alias Recipes.Data

  alias Recipes.Data.Photo
  alias Recipes.Data.Recipe

  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash} current_user={@current_user}>
      <.main_content>
        <div class="flex flex-col gap-6">
          <div class="rounded-xl border border-primary/25 bg-base-200/80 p-4 shadow-lg backdrop-blur-sm">
            <.search_bar form_data={@form_data} />
            <.tag_cloud tags={@tags} />
          </div>
          <div
            id="recipes"
            phx-update="stream"
            class="flex flex-wrap gap-6 justify-center sm:justify-evenly"
          >
            <div
              :for={{id, recipe} <- @streams.recipes}
              id={id}
              class="group rounded-xl border border-primary/25 bg-base-200 p-3 shadow-lg transition-all duration-200 hover:-translate-y-1 hover:border-primary hover:shadow-[0_0_24px_rgba(255,107,26,0.25)]"
              data-test="recipe"
            >
              <.link
                navigate={~p"/recipes/#{recipe.id}"}
                class="text-center break-words block w-[300px] sm:w-[310px]"
              >
                <.main_photo photo={Recipe.first_photo(recipe)} />
                <label
                  class="block cursor-pointer text-center mt-2.5 px-1 font-semibold text-base text-base-content group-hover:text-primary transition-colors"
                  for={id}
                >
                  {recipe.title}
                </label>
                <div
                  class="mt-1 text-xs font-mono tracking-wide text-secondary/90 min-h-4"
                  data-test="tags"
                >
                  {Enum.map(recipe.tags, & &1.name) |> Enum.join(", ")}
                </div>
              </.link>
            </div>
          </div>
        </div>

        <:action position="right">
          <.label_button
            href={~p(/recipes/new)}
            icon="hero-plus"
            type="button"
            label="New"
            class="btn btn-primary min-w-32 font-semibold shadow-lg shadow-primary/30 hover:shadow-primary/50"
          />
        </:action>
        <:action position="right">
          <.label_button
            href={~p(/imports/new)}
            icon="hero-cloud-arrow-down"
            type="button"
            color="emerald"
            label="Import"
            class="btn btn-secondary min-w-32 font-semibold shadow-lg shadow-secondary/25 hover:shadow-secondary/45"
          />
        </:action>
      </.main_content>
    </Layouts.app>
    """
  end

  defp tag_cloud(assigns) do
    ~H"""
    <div class="mt-3 flex gap-2 justify-center flex-wrap" data-test="tag-cloud">
      <a :for={tag <- @tags} phx-click="click-tag" phx-value-tag-name={tag.name} href="#">
        <.tag name={tag.name} />
      </a>
    </div>
    """
  end

  defp search_bar(assigns) do
    ~H"""
    <div data-test="search-bar" class="flex gap-2 items-center">
      <.form for={@form_data} phx-change="change-query" id="search-form" class="flex-1">
        <.input
          type="text"
          field={@form_data[:query]}
          placeholder={gettext("Search")}
          phx-debounce="100"
        />
      </.form>
      <button
        type="button"
        phx-click="clear-search"
        data-test="clear-search-button"
        title="Clear search"
        class="btn btn-ghost btn-square mb-2 border border-primary/30 text-base-content/80 hover:border-primary hover:bg-primary/15 hover:text-primary"
      >
        <.icon name="hero-x-mark" class="size-5" />
      </button>
    </div>
    """
  end

  defp main_photo(assigns) do
    ~H"""
    <div class="overflow-hidden w-full h-[220px] mx-auto rounded-lg border border-base-content/10 group-hover:border-primary/40 transition-colors">
      <img
        :if={assigns.photo}
        src={"/photos/#{Photo.filename(@photo)}"}
        class="object-cover w-full h-full transition-transform duration-300 group-hover:scale-105"
      />
      <img
        :if={!assigns.photo}
        src="/images/meal_placeholder.jpg"
        class="object-cover w-full h-full transition-transform duration-300 group-hover:scale-105"
      />
    </div>
    """
  end

  def mount(_params, _session, socket) do
    socket =
      socket
      |> assign(:tags, Data.list_tags() |> Enum.uniq_by(& &1.name))
      |> apply_query("")

    {:ok, socket}
  end

  def handle_event("click-tag", %{"tag-name" => name}, socket) do
    {:noreply, apply_query(socket, name)}
  end

  def handle_event("change-query", %{"query" => query}, socket) do
    {:noreply, apply_query(socket, query)}
  end

  def handle_event("clear-search", _, socket) do
    {:noreply, apply_query(socket, "")}
  end

  defp apply_query(socket, query) do
    recipes =
      if String.length(query) > 0 do
        Data.list_recipes_by_tag_or_title(query)
      else
        Data.list_recipes()
      end

    socket
    |> assign(:form_data, to_form(%{"query" => query}))
    |> stream(:recipes, recipes, reset: true)
  end
end
