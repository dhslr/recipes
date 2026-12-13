# Recipes App

Recipes is a [Phoenix LiveView](https://github.com/phoenixframework/phoenix_live_view) web app to manage your favorit cooking recipes. 

## Run development version
First make sure you have [elixir](https://elixir-lang.org/install.html) installed. 

  * Setup the project with `mix setup`
  * Start a development server with `mix phx.server`

Now you can visit [`localhost:4000`](http://localhost:4000) from your browser.
> If you have [nix](https://nixos.org/download/#nix-install-linux) installed, you can wrap up a nix shell providing elixir by running `nix-shell` inside the root directory of this repository.

## Run release version with docker
This repository contains a `docker-compose.yml` that runs a release version of the recipes app and sets up a postgres database. Make sure to pass the required environment configuration variables. You can create a `.env` file for this. See the [.env.example](.env.example) file for details.

```sh
docker-compose up -d
```
For more information check the phoenix [deployment guides](https://hexdocs.pm/phoenix/deployment.html).

## NixOS / Release Runtime Configuration
You can build the release package with `nix build` (exports `packages.<system>.default`).

Runtime environment variables:
  * `DATABASE_URL` - PostgreSQL connection URL. For Unix domain sockets, keep a non-empty host (omitting `localhost` raises `Ecto.InvalidURLError`), e.g. `ecto://recipes@localhost/recipes?socket_dir=/run/postgresql`, or set `DATABASE_SOCKET_DIR=/run/postgresql` alongside `ecto://recipes@localhost/recipes`.
  * `PHOTOS_DIR` - Directory where uploaded recipe photos are stored and served at `/photos` (defaults to `priv/static/photos`).
  * `RELEASE_DISTRIBUTION` - Set to `none` for single-node deployments without Erlang distribution (a cookie will be generated automatically if `RELEASE_COOKIE` is unset).

## Backup
There are backup and restore scripts inside the [scripts](./scripts) directory that also use the environment variables defined in the `.env` file.
