{
  description = "rpg2d: Godot 4 top-down action RPG dev environment";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
  };

  outputs = { self, nixpkgs }:
    let
      systems = [ "x86_64-linux" "aarch64-linux" ];
      forAllSystems = f: nixpkgs.lib.genAttrs systems (system: f (import nixpkgs {
        inherit system;
        # Aseprite is unfree; allow only that package.
        config.allowUnfreePredicate = pkg: builtins.elem (nixpkgs.lib.getName pkg) [ "aseprite" ];
      }));
    in
    {
      devShells = forAllSystems (pkgs: {
        default = pkgs.mkShell {
          packages = with pkgs; [
            # Engine
            godot_4          # editor + headless runner (tests: see CLAUDE.md)
            gdtoolkit_4      # gdformat / gdlint for GDScript

            # Art
            aseprite         # pixel art + animation (unfree; swap for pixelorama/libresprite)
            # pixelorama
            # ldtk           # level editor, if hand-built rooms outgrow Godot's TileMap

            # Audio
            sfxr             # retro sound effect generator
            ffmpeg           # writes the .ogg files of tools/build_audio.gd; recordings
            # audacity

            # Misc
            git
            imagemagick      # batch sprite/palette conversions in tools/
          ];

          shellHook = ''
            echo "rpg2d dev shell: $(godot --version 2>/dev/null)"
            echo "  godot --path . -e        open editor"
            echo "  gdformat src tests && gdlint src tests"
          '';
        };
      });

      formatter = forAllSystems (pkgs: pkgs.nixfmt-rfc-style);
    };
}
