from __future__ import annotations

import argparse
import re
import sys
import xml.etree.ElementTree as ET
from pathlib import Path


ROOT = Path(__file__).resolve().parents[1]
DEFAULT_PACKAGE = ROOT / "build" / "LaunchGateQA.rbxmx"
REQUIRED_MODULES = {"Config", "Defaults", "Persistence", "Report", "Scanner", "Status", "UI"}
FORBIDDEN_PATTERNS = {
    r"require\s*\(\s*\d+\s*\)": "remote numeric require",
    r"loadstring\s*\(": "loadstring",
    r"HttpService\s*:\s*(GetAsync|PostAsync|RequestAsync)": "outbound HTTP",
    r"\bgetfenv\s*\(": "getfenv",
    r"\bsetfenv\s*\(": "setfenv",
}


def source_text(item: ET.Element) -> str:
    node = item.find("./Properties/ProtectedString[@name='Source']")
    return node.text if node is not None and node.text is not None else ""


def item_name(item: ET.Element) -> str:
    node = item.find("./Properties/string[@name='Name']")
    return node.text if node is not None and node.text is not None else ""


def validate(package_path: Path) -> list[str]:
    errors: list[str] = []
    try:
        root = ET.parse(package_path).getroot()
    except (OSError, ET.ParseError) as exc:
        return [f"package is not readable XML: {exc}"]

    if root.tag != "roblox" or root.attrib.get("version") != "4":
        errors.append("package root must be <roblox version='4'>")

    items = list(root.iter("Item"))
    names = {item_name(node) for node in items}
    missing = REQUIRED_MODULES - names
    if missing:
        errors.append("missing modules: " + ", ".join(sorted(missing)))
    if "Main" not in names or "LaunchGateQA" not in names:
        errors.append("package needs LaunchGateQA root and Main script")

    all_source = "\n".join(source_text(node) for node in items)
    for pattern, label in FORBIDDEN_PATTERNS.items():
        if re.search(pattern, all_source):
            errors.append(f"forbidden implementation detected: {label}")

    required_tokens = [
        "CreateDockWidgetPluginGuiAsync",
        "LaunchGateConfig",
        "LaunchGateReports",
        "NOT_RUN",
        "NO-GO",
        "A READY result means configured checks passed",
    ]
    for token in required_tokens:
        if token not in all_source:
            errors.append(f"missing contract token: {token}")

    return errors


def main() -> int:
    parser = argparse.ArgumentParser(description="Validate the packaged LaunchGate QA plugin.")
    parser.add_argument("package", nargs="?", type=Path, default=DEFAULT_PACKAGE)
    args = parser.parse_args()
    errors = validate(args.package)
    if errors:
        for error in errors:
            print("ERROR:", error)
        return 1
    print(f"OK: {args.package.resolve()}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
