defmodule Recipes.Data.PhotoTest do
  alias Recipes.Data.Photo
  use Recipes.DataCase

  describe "photos" do
    test "photo with valid caption and recipe" do
      changeset = Photo.changeset(%Photo{}, %{caption: "a caption", recipe_id: 1})
      assert changeset.valid?
    end

    test "photo with position" do
      changeset = Photo.changeset(%Photo{}, %{caption: "a caption", recipe_id: 1}, 1)
      assert changeset.valid?
    end

    test "filename, get filename of photo" do
      filename = Photo.filename(%Photo{id: 42, caption: "first", recipe_id: 23})

      assert filename == "recipe_23_42.jpg"
    end

    test "filename, returns nil for nil" do
      filename = Photo.filename(nil)

      assert filename == nil
    end

    test "photos_dir/0 reads configured :photos_dir at runtime" do
      original_dir = Application.fetch_env!(:recipes, :photos_dir)

      on_exit(fn ->
        Application.put_env(:recipes, :photos_dir, original_dir)
      end)

      assert Photo.photos_dir() == original_dir

      Application.put_env(:recipes, :photos_dir, "/tmp/custom_photos_dir")
      assert Photo.photos_dir() == "/tmp/custom_photos_dir"
    end
  end
end
