from __future__ import annotations

import argparse
import html
from pathlib import Path


ROOT = Path(__file__).resolve().parents[1]
SOURCE_ROOT = ROOT / "src"
DEFAULT_OUTPUT = ROOT / "build" / "LaunchGateQA.rbxmx"


def cdata(source: str) -> str:
    return source.replace("]]>", "]]]]><![CDATA[>")


def properties(name: str, source: str | None = None) -> str:
    values = [f'<string name="Name">{html.escape(name)}</string>']
    if source is not None:
        values.insert(0, f'<ProtectedString name="Source"><![CDATA[{cdata(source)}]]></ProtectedString>')
    return "\n".join(values)


def item(class_name: str, name: str, referent: str, source: str | None = None, children: str = "") -> str:
    return (
        f'<Item class="{class_name}" referent="{referent}">\n'
        f'<Properties>\n{properties(name, source)}\n</Properties>\n'
        f'{children}\n'
        f'</Item>'
    )


def build_xml() -> str:
    main_source = (SOURCE_ROOT / "Main.server.lua").read_text(encoding="utf-8")
    module_items: list[str] = []
    for index, module_path in enumerate(sorted((SOURCE_ROOT / "Modules").glob("*.lua")), start=10):
        module_items.append(
            item("ModuleScript", module_path.stem, f"RBX{index}", module_path.read_text(encoding="utf-8"))
        )

    modules_folder = item("Folder", "Modules", "RBX2", children="\n".join(module_items))
    main_script = item("Script", "Main", "RBX1", main_source)
    root_model = item("Model", "LaunchGateQA", "RBX0", children=f"{main_script}\n{modules_folder}")
    return (
        '<?xml version="1.0" encoding="utf-8"?>\n'
        '<roblox version="4">\n'
        '<External>null</External>\n'
        '<External>nil</External>\n'
        f'{root_model}\n'
        '</roblox>\n'
    )


def main() -> int:
    parser = argparse.ArgumentParser(description="Package LaunchGate QA as a Studio-importable RBXMX model.")
    parser.add_argument("--output", type=Path, default=DEFAULT_OUTPUT)
    args = parser.parse_args()
    args.output.parent.mkdir(parents=True, exist_ok=True)
    args.output.write_text(build_xml(), encoding="utf-8")
    print(args.output.resolve())
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
