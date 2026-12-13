{
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    systems.url = "github:nix-systems/default";
    devenv.url = "github:cachix/devenv";
    devenv.inputs.nixpkgs.follows = "nixpkgs";
  };
  nixConfig = {
    extra-trusted-public-keys = "devenv.cachix.org-1:w1cLUi8dv3hnoSPGAuibQv+f9TZLr6cv/Hm9XgU50cw=";
    extra-substituters = "https://devenv.cachix.org";
  };

  outputs = { self, nixpkgs, devenv, systems, ... } @ inputs:
    let
      forEachSystem = nixpkgs.lib.genAttrs (import systems);
    in
    {
      packages = forEachSystem (system:
        let
          pkgs = nixpkgs.legacyPackages.${system};
          beamPackages = pkgs.beamPackages;
          pname = "recipes";
          version =
            let
              m = builtins.match ''.*version:[[:space:]]*"([^"]+)".*'' (builtins.readFile ./mix.exs);
            in
            if m != null then builtins.head m else "0.0.0";

          src = pkgs.lib.cleanSourceWith {
            src = ./.;
            filter = path: type:
              let
                baseName = baseNameOf (toString path);
                relPath = pkgs.lib.removePrefix (toString ./. + "/") (toString path);
              in
              !(
                baseName == "_build"
                || baseName == "deps"
                || baseName == ".direnv"
                || baseName == "erl_crash.dump"
                || relPath == "assets/node_modules"
              )
              && pkgs.lib.cleanSourceFilter path type;
          };

          mixFodDeps = beamPackages.fetchMixDeps {
            inherit pname version src;
            hash = "sha256-VrR7iblpqlG4DTF73fd6IcBZwDnZeLWZdCaviq8NU5U=";
          };

          lexborRev = "244b84956a6dc7eec293781d051354f351274c46";
          lexbor = pkgs.fetchFromGitHub {
            owner = "lexbor";
            repo = "lexbor";
            rev = lexborRev;
            hash = "sha256-Oup/lGU8a9Dqfho4Llg39t9Y9n4xfUmGk0772OkpnLQ=";
          };

          mdexCargoVendor = pkgs.rustPlatform.fetchCargoVendor {
            name = "mdex-native-nif-vendor";
            src = "${mixFodDeps}/mdex_native/native/mdex_native_nif";
            hash = "sha256-TEJgauAqag2wKTi8TM+OFQja7Gc5l7OIfIzWYWd/+7Y=";
          };
        in
        {
          default = beamPackages.mixRelease {
            inherit pname version src mixFodDeps;

            dontUseCmakeConfigure = true;

            nativeBuildInputs = [
              pkgs.cargo
              pkgs.cmake
              pkgs.esbuild
              pkgs.rustc
              pkgs.tailwindcss_4
            ];

            env = {
              ESBUILD_PATH = "${pkgs.esbuild}/bin/esbuild";
              TAILWIND_PATH = "${pkgs.tailwindcss_4}/bin/tailwindcss";
              LAZY_HTML_FORCE_BUILD = "true";
              MDEX_NATIVE_BUILD = "true";
              RUSTLER_PRECOMPILED_FORCE_BUILD_ALL = "true";
              MDEX_NATIVE_USE_LEGACY_ARTIFACTS = "false";
            };

            preConfigure = ''
              export CARGO_BUILD_JOBS="''${CARGO_BUILD_JOBS:-$NIX_BUILD_CORES}"

              mkdir -p "$MIX_DEPS_PATH/lazy_html/_build/c/third_party/lexbor"
              cp -R --no-preserve=mode "${lexbor}" "$MIX_DEPS_PATH/lazy_html/_build/c/third_party/lexbor/${lexborRev}"

              if [ -f "${mdexCargoVendor}/.cargo/config.toml" ]; then
                sed "s|@vendor@|${mdexCargoVendor}|g" "${mdexCargoVendor}/.cargo/config.toml" \
                  >> "$MIX_DEPS_PATH/mdex_native/native/mdex_native_nif/.cargo/config.toml"
              else
                cat >> "$MIX_DEPS_PATH/mdex_native/native/mdex_native_nif/.cargo/config.toml" <<EOF

[source."crates-io"]
replace-with = "vendored-sources"

[source."vendored-sources"]
directory = "${mdexCargoVendor}"
EOF
              fi
            '';

            postBuild = ''
              mix do deps.loadpaths --no-deps-check + assets.deploy
            '';

            meta = {
              description = "Phoenix LiveView web app to manage cooking recipes";
              mainProgram = "recipes";
            };
          };

          devenv-up = self.devShells.${system}.default.config.procfileScript;
          devenv-test = self.devShells.${system}.default.config.test;
        });

      devShells = forEachSystem
        (system:
          let
            pkgs = nixpkgs.legacyPackages.${system};
          in
          {
            default = devenv.lib.mkShell {
              inherit inputs pkgs;
              modules = [{
                  languages.javascript.enable = true;
                  languages.javascript.npm.enable = true;
                  packages = [
                      pkgs.elixir
                      pkgs.erlang
                  ];
                }
              ];
            };
          });
    };
}
