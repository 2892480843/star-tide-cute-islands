"""Assemble the scene-bound room script while preserving editor script identifiers."""

import argparse
from pathlib import Path


ROOT = Path(__file__).resolve().parents[1]


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("installed_script", type=Path, nargs="+")
    args = parser.parse_args()

    script = (ROOT / "runtime/wish_room_host.lua").read_text(encoding="utf-8")
    for name, module in (("Room", "modules.wish_room"), ("Pose", "runtime.wish_pose")):
        source = (ROOT / module.replace(".", "/")).with_suffix(".lua").read_text(encoding="utf-8")
        dependency = f'local {name} = require("{module}")'
        script = script.replace(dependency, f"local {name} = (function()\n{source}end)()")

    for path in args.installed_script:
        lines = path.read_text(encoding="utf-8").splitlines()
        headers = [line for line in lines[:2] if line.startswith(("---@id ", "---@referenceName "))]
        if not headers or not headers[0].startswith("---@id "):
            parser.error(f"{path} has no editor-generated script ID")
        path.write_text("\n".join(headers) + "\n\n" + script, encoding="utf-8")


if __name__ == "__main__":
    main()
