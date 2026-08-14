#!/usr/bin/env python3
"""Dependency-free integrity checks for the public QA portfolio."""

from __future__ import annotations

import csv
import json
import re
import sys
import xml.etree.ElementTree as ET
from pathlib import Path
from urllib.parse import unquote


ROOT = Path(__file__).resolve().parents[1]
MARKDOWN_LINK = re.compile(r"!?\[[^\]]*\]\(([^)]+)\)")
TEST_ID = re.compile(r"^TC-\d{3}$")
REQUIREMENT_ID = re.compile(r"^REQ-\d{2}$")
SECRET_PATTERNS = {
    "GitHub token": re.compile(r"gh[oprsu]_[A-Za-z0-9]{20,}"),
    "private key": re.compile(r"-----BEGIN (?:RSA |EC |OPENSSH )?PRIVATE KEY-----"),
}

EXPECTED_COUNTS = {
    "test_cases": 30,
    "requirements": 25,
    "automated_checks": 32,
    "p1_defects": 2,
}

REQUIRED_DIRECTORIES = (
    "assets",
    "case-study",
    "defects",
    "evidence",
    "evidence/screenshots",
    "test-artifacts",
    "tools",
    "tools/tests",
    ".github/workflows",
)

REQUIRED_EVIDENCE = (
    "evidence/automated-test-run-2026-08-13.txt",
    "evidence/device-observations.md",
    "evidence/playtest-session-report.md",
    "evidence/ray-filter-reproduction.json",
    "evidence/remote-validation.json",
    "evidence/scene-analysis-summary.json",
    "evidence/screenshots/arena-lobby-overlook.jpg",
    "evidence/screenshots/arena-lobby-overlook.svg",
    "evidence/screenshots/automation-result.svg",
    "evidence/screenshots/device-matrix.svg",
    "evidence/screenshots/shop-desktop-runtime-sanitized.jpg",
    "evidence/screenshots/shop-five-categories.svg",
    "evidence/screenshots/shop-iphone17-runtime-sanitized.jpg",
    "evidence/screenshots/shop-xbox-runtime-sanitized.jpg",
)


def local_target(raw_target: str) -> str | None:
    """Return a decoded local path from a Markdown target, or None for external/anchor links."""
    target = raw_target.strip()
    if target.startswith("<") and target.endswith(">"):
        target = target[1:-1]
    if " \"" in target:
        target = target.split(" \"", 1)[0]
    lowered = target.lower()
    if not target or target.startswith("#") or lowered.startswith(("http://", "https://", "mailto:")):
        return None
    return unquote(target.split("#", 1)[0].split("?", 1)[0])


def validate_markdown_links(root: Path) -> list[str]:
    errors: list[str] = []
    for document in root.rglob("*.md"):
        if ".git" in document.parts:
            continue
        text = document.read_text(encoding="utf-8")
        for match in MARKDOWN_LINK.finditer(text):
            target = local_target(match.group(1))
            if target is None:
                continue
            resolved = (document.parent / target).resolve()
            try:
                resolved.relative_to(root.resolve())
            except ValueError:
                errors.append(f"{document.relative_to(root)}: link escapes repository: {target}")
                continue
            if not resolved.exists():
                line = text.count("\n", 0, match.start()) + 1
                errors.append(f"{document.relative_to(root)}:{line}: missing link target: {target}")
    return errors


def validate_json_and_svg(root: Path) -> list[str]:
    errors: list[str] = []
    for path in root.rglob("*.json"):
        try:
            json.loads(path.read_text(encoding="utf-8"))
        except (OSError, UnicodeError, json.JSONDecodeError) as exc:
            errors.append(f"{path.relative_to(root)}: invalid JSON: {exc}")
    for path in root.rglob("*.svg"):
        try:
            ET.parse(path)
        except (OSError, ET.ParseError) as exc:
            errors.append(f"{path.relative_to(root)}: invalid SVG: {exc}")
    return errors


def read_csv(path: Path) -> tuple[list[dict[str, str]], list[str]]:
    errors: list[str] = []
    try:
        with path.open("r", encoding="utf-8-sig", newline="") as handle:
            reader = csv.DictReader(handle)
            rows = list(reader)
            if not reader.fieldnames:
                errors.append(f"{path}: missing CSV header")
            return rows, errors
    except (OSError, UnicodeError, csv.Error) as exc:
        return [], [f"{path}: invalid CSV: {exc}"]


def split_test_ids(value: str) -> list[str]:
    return [item.strip() for item in re.split(r"[;,]", value) if item.strip()]


def validate_test_data(root: Path) -> list[str]:
    errors: list[str] = []
    cases_path = root / "test-artifacts/test-cases.csv"
    trace_path = root / "test-artifacts/traceability-matrix.csv"
    cases, case_errors = read_csv(cases_path)
    trace, trace_errors = read_csv(trace_path)
    errors.extend(case_errors + trace_errors)

    required_case_fields = {
        "Test Case ID", "Title", "Objective", "Preconditions", "Test Data", "Steps",
        "Expected Result", "Actual Result", "Status", "Severity if Failed", "Evidence/Notes",
    }
    if cases and not required_case_fields.issubset(cases[0]):
        errors.append(f"{cases_path.relative_to(root)}: required columns are missing")

    case_ids: list[str] = []
    allowed_statuses = {"PASS", "FAIL", "BLOCKED", "NOT RUN"}
    allowed_severities = {"P0", "P1", "P2", "P3"}
    for index, row in enumerate(cases, start=2):
        case_id = row.get("Test Case ID", "").strip()
        case_ids.append(case_id)
        if not TEST_ID.fullmatch(case_id):
            errors.append(f"{cases_path.relative_to(root)}:{index}: invalid test ID {case_id!r}")
        if row.get("Status", "").strip() not in allowed_statuses:
            errors.append(f"{cases_path.relative_to(root)}:{index}: invalid status")
        if row.get("Severity if Failed", "").strip() not in allowed_severities:
            errors.append(f"{cases_path.relative_to(root)}:{index}: invalid severity")
    if len(case_ids) != len(set(case_ids)):
        errors.append(f"{cases_path.relative_to(root)}: duplicate test IDs")
    if len(cases) != EXPECTED_COUNTS["test_cases"]:
        errors.append(f"{cases_path.relative_to(root)}: expected 30 cases, found {len(cases)}")

    requirement_ids: list[str] = []
    case_id_set = set(case_ids)
    for index, row in enumerate(trace, start=2):
        requirement_id = row.get("Requirement ID", "").strip()
        requirement_ids.append(requirement_id)
        if not REQUIREMENT_ID.fullmatch(requirement_id):
            errors.append(f"{trace_path.relative_to(root)}:{index}: invalid requirement ID {requirement_id!r}")
        for case_id in split_test_ids(row.get("Test Cases", "")):
            if case_id not in case_id_set:
                errors.append(f"{trace_path.relative_to(root)}:{index}: unknown test ID {case_id}")
    if len(requirement_ids) != len(set(requirement_ids)):
        errors.append(f"{trace_path.relative_to(root)}: duplicate requirement IDs")
    if len(trace) != EXPECTED_COUNTS["requirements"]:
        errors.append(f"{trace_path.relative_to(root)}: expected 25 requirements, found {len(trace)}")
    return errors


def validate_defects(root: Path) -> list[str]:
    errors: list[str] = []
    required_markers = (
        "- Status:", "- Severity:", "- Build found:", "- Build fixed:",
        "## Summary", "## Reproduction", "## Expected", "## Actual",
    )
    defect_files = sorted((root / "defects").glob("BUG-*.md"))
    if len(defect_files) != EXPECTED_COUNTS["p1_defects"]:
        errors.append(f"defects: expected two completed defect reports, found {len(defect_files)}")
    for path in defect_files:
        text = path.read_text(encoding="utf-8")
        for marker in required_markers:
            if marker not in text:
                errors.append(f"{path.relative_to(root)}: missing required field {marker}")
        if "- Severity: P1" not in text:
            errors.append(f"{path.relative_to(root)}: portfolio defect must retain verified P1 severity")
    return errors


def validate_structure_and_evidence(root: Path) -> list[str]:
    errors: list[str] = []
    for relative in REQUIRED_DIRECTORIES:
        directory = root / relative
        if not directory.is_dir():
            errors.append(f"missing required directory: {relative}")
        elif not any(path.is_file() for path in directory.rglob("*")):
            errors.append(f"empty directory: {relative}")
    for relative in REQUIRED_EVIDENCE:
        path = root / relative
        if not path.is_file():
            errors.append(f"missing required evidence: {relative}")
        elif path.stat().st_size == 0:
            errors.append(f"empty evidence file: {relative}")

    templates = {
        path.relative_to(root).as_posix()
        for path in root.rglob("*")
        if path.is_file() and "TEMPLATE" in path.name.upper()
    }
    allowed = {"defects/REUSABLE_DEFECT_TEMPLATE.md"}
    if templates != allowed:
        errors.append(f"template inventory mismatch: expected {sorted(allowed)}, found {sorted(templates)}")

    raw_log = (root / "evidence/automated-test-run-2026-08-13.txt").read_text(encoding="utf-8")
    if "[SUMMARY] 32 run, 32 passed, 0 failed" not in raw_log:
        errors.append("automation evidence does not contain the verified 32/32 summary")
    return errors


def validate_secrets(root: Path) -> list[str]:
    errors: list[str] = []
    text_extensions = {".md", ".csv", ".json", ".txt", ".py", ".yml", ".yaml", ".svg"}
    for path in root.rglob("*"):
        if not path.is_file() or ".git" in path.parts or path.suffix.lower() not in text_extensions:
            continue
        try:
            text = path.read_text(encoding="utf-8")
        except UnicodeError:
            continue
        for label, pattern in SECRET_PATTERNS.items():
            if pattern.search(text):
                errors.append(f"{path.relative_to(root)}: possible {label}")
    return errors


def run(root: Path = ROOT) -> list[str]:
    checks = (
        ("Markdown links", validate_markdown_links),
        ("JSON and SVG", validate_json_and_svg),
        ("test data and traceability", validate_test_data),
        ("defect reports", validate_defects),
        ("structure and evidence", validate_structure_and_evidence),
        ("secret patterns", validate_secrets),
    )
    errors: list[str] = []
    for label, check in checks:
        check_errors = check(root)
        if check_errors:
            print(f"[FAIL] {label}: {len(check_errors)} issue(s)")
            errors.extend(check_errors)
        else:
            print(f"[PASS] {label}")
    return errors


def main() -> int:
    errors = run()
    if errors:
        for error in errors:
            print(f"  - {error}")
        print(f"[SUMMARY] portfolio validation failed with {len(errors)} issue(s)")
        return 1
    print("[SUMMARY] portfolio validation passed")
    return 0


if __name__ == "__main__":
    sys.exit(main())
