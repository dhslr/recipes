defmodule RecipesWeb.FeatureCase do
  @moduledoc """
  This module defines the test case to be used by
  feature (e2e) tests than are run in a browser.
  """

  use ExUnit.CaseTemplate

  using do
    quote do
      import RecipesWeb.FeatureCase

      use PhoenixTest.Playwright.Case, async: true, headless: true
      # use PhoenixTest.Playwright.Case, async: true, headless: false, slow_mo: :timer.seconds(1)

      setup :setup_user
    end
  end

  def setup_user(_context) do
    password = :crypto.strong_rand_bytes(12) |> Base.url_encode64()
    user = Recipes.AccountsFixtures.user_fixture(%{password: password})
    {:ok, user: user, password: password}
  end
end
