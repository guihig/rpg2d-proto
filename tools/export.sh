#!/usr/bin/env bash
# Exports release builds of the game into export/ (gitignored).
#   tools/export.sh            Linux and Windows
#   tools/export.sh linux      only one (preset names: see export_presets.cfg)
# Run from the project folder; it enters `nix develop` itself if Godot is not on PATH.
# The export templates come from nixpkgs as pinned by flake.lock (godot-export-templates-bin),
# so they always match the engine. Godot finds them through XDG_DATA_HOME, pointed at a
# folder in .tmp/ for this run only; nothing is installed in your home folder.
set -euo pipefail

cd "$(dirname "$0")/.."

if ! command -v godot >/dev/null; then
	exec nix develop -c "$0" "$@"
fi

targets=("$@")
if [ ${#targets[@]} -eq 0 ]; then
	targets=(linux windows)
fi

templates=$(nix build --inputs-from . nixpkgs#godot-export-templates-bin --no-link \
	--print-out-paths)
version=$(ls "$templates/share/godot/export_templates")
engine=$(godot --version | cut -d. -f1-4)
if [ "$version" != "$engine" ]; then
	echo "export templates are $version but Godot is $engine" >&2
	exit 1
fi

data=.tmp/export_data
mkdir -p "$data/godot/export_templates"
ln -sfn "$templates/share/godot/export_templates/$version" \
	"$data/godot/export_templates/$version"
export XDG_DATA_HOME="$PWD/$data"

godot --headless --import >/dev/null 2>&1

for target in "${targets[@]}"; do
	case "$target" in
	linux) preset=Linux out=export/linux/rpg2d.x86_64 ;;
	windows) preset=Windows out=export/windows/rpg2d.exe ;;
	*)
		echo "unknown target '$target' (linux, windows)" >&2
		exit 1
		;;
	esac
	mkdir -p "$(dirname "$out")"
	echo "exporting $preset -> $out"
	godot --headless --export-release "$preset" "$out" >.tmp/export_data/$target.log 2>&1 || {
		tail -20 ".tmp/export_data/$target.log" >&2
		exit 1
	}
	ls -lh "$out" | awk '{print "  " $5}'
done
