from __future__ import annotations

import sys
import xml.etree.ElementTree as ET
from pathlib import Path


ROOT = Path(__file__).resolve().parent
SAMPLE = ROOT / "sample" / "LaunchGateSmokeTest.rbxlx"
CONFIG = ROOT / "sample" / "LaunchGateConfig.lua"


def item_name(item: ET.Element) -> str:
    node = item.find("./Properties/string[@name='Name']")
    return node.text if node is not None and node.text is not None else ""


def children_by_name(item: ET.Element) -> dict[str, ET.Element]:
    return {item_name(child): child for child in item.findall("./Item")}


def validate() -> list[str]:
    errors: list[str] = []
    required_files = [
        ROOT / "README.md",
        ROOT / "PRIVATE_UPLOAD.md",
        ROOT / "CLEAN_PROFILE_TEST.md",
        ROOT / "SCREENSHOT_CHECKLIST.md",
        ROOT / "RESULTS_TEMPLATE.md",
        ROOT / "sample" / "README.md",
        SAMPLE,
        CONFIG,
    ]
    for path in required_files:
        if not path.is_file():
            errors.append(f"missing file: {path.relative_to(ROOT)}")

    if errors:
        return errors

    try:
        document = ET.parse(SAMPLE).getroot()
    except ET.ParseError as exc:
        return [f"sample is not valid XML: {exc}"]

    if document.tag != "roblox" or document.attrib.get("version") != "4":
        errors.append("sample root must be <roblox version='4'>")

    roots = {item_name(item): item for item in document.findall("./Item")}
    for service, class_name in {
        "Workspace": "Workspace",
        "ReplicatedStorage": "ReplicatedStorage",
        "ServerStorage": "ServerStorage",
    }.items():
        item = roots.get(service)
        if item is None or item.attrib.get("class") != class_name:
            errors.append(f"sample needs root {service} service")

    workspace = roots.get("Workspace")
    if workspace is not None:
        baseplate = children_by_name(workspace).get("Baseplate")
        anchored = baseplate.find("./Properties/bool[@name='Anchored']") if baseplate is not None else None
        if baseplate is None or baseplate.attrib.get("class") != "Part":
            errors.append("sample needs Workspace.Baseplate Part")
        elif anchored is None or anchored.text != "true":
            errors.append("Workspace.Baseplate must be anchored")

    replicated = roots.get("ReplicatedStorage")
    if replicated is not None:
        replicated_children = children_by_name(replicated)
        remotes = replicated_children.get("Remotes")
        config_module = replicated_children.get("LaunchGateConfig")
        if remotes is None or remotes.attrib.get("class") != "Folder":
            errors.append("sample needs ReplicatedStorage.Remotes Folder")
        else:
            ping = children_by_name(remotes).get("Ping")
            if ping is None or ping.attrib.get("class") != "RemoteEvent":
                errors.append("sample needs ReplicatedStorage.Remotes.Ping RemoteEvent")
        if config_module is None or config_module.attrib.get("class") != "ModuleScript":
            errors.append("sample needs ReplicatedStorage.LaunchGateConfig ModuleScript")
        else:
            source = config_module.find("./Properties/ProtectedString[@name='Source']")
            embedded = source.text if source is not None and source.text is not None else ""
            if embedded.replace("\r\n", "\n").strip() != CONFIG.read_text(encoding="utf-8").replace("\r\n", "\n").strip():
                errors.append("embedded LaunchGateConfig differs from sample/LaunchGateConfig.lua")

    instructions = (ROOT / "CLEAN_PROFILE_TEST.md").read_text(encoding="utf-8")
    for token in ["HOLD", "NO-GO", "READY", "Export report to ServerStorage", "Manual gates not run: 7"]:
        if token not in instructions:
            errors.append(f"clean-profile instructions are missing expected token: {token}")

    checklist = (ROOT / "SCREENSHOT_CHECKLIST.md").read_text(encoding="utf-8")
    for filename in [
        "LG-PU-02-hold.png",
        "LG-PU-03-nogo.png",
        "LG-PU-04-ready.png",
        "LG-PU-05-report.png",
        "LG-PU-06-exported-report.png",
    ]:
        if filename not in checklist:
            errors.append(f"screenshot checklist is missing {filename}")

    upload = (ROOT / "PRIVATE_UPLOAD.md").read_text(encoding="utf-8")
    if "Distribute on Creator Store" not in upload or "Do not enable" not in upload:
        errors.append("private-upload instructions must explicitly keep public distribution off")

    return errors


def main() -> int:
    errors = validate()
    if errors:
        for error in errors:
            print("ERROR:", error)
        return 1
    print(f"OK: {ROOT}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
