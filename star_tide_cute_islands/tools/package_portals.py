"""Bundle an editor-bound route script while retaining the SDK's registered identity."""

import argparse
from pathlib import Path


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("installed_script", type=Path)
    parser.add_argument("--entry", choices=("phase1_portals", "parkour_course"), default="phase1_portals")
    args = parser.parse_args()
    root = Path(__file__).resolve().parents[1]
    registry = (root / "config/world_registry.lua").read_text(encoding="utf-8")
    source = (root / "runtime" / (args.entry + ".lua")).read_text(encoding="utf-8")
    header = args.installed_script.read_text(encoding="utf-8").splitlines()[:2]
    if len(header) != 2 or not header[0].startswith("---@id ") or not header[1].startswith("---@referenceName "):
        parser.error("the installed script is missing editor-generated headers")
    dependency = 'local Registry = require("config.world_registry")'
    if not source.startswith(dependency + "\n"):
        parser.error("the route entry point is missing the registry import")
    bundle = f"local Registry = (function()\n{registry.rstrip()}\nend)()"
    args.installed_script.write_text(
        "\n".join(header) + "\n\n" + bundle + source[len(dependency):], encoding="utf-8"
    )


if __name__ == "__main__":
    main()
