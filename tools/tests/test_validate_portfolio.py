from __future__ import annotations

import importlib.util
import unittest
from pathlib import Path


MODULE_PATH = Path(__file__).resolve().parents[1] / "validate_portfolio.py"
SPEC = importlib.util.spec_from_file_location("validate_portfolio", MODULE_PATH)
assert SPEC and SPEC.loader
validator = importlib.util.module_from_spec(SPEC)
SPEC.loader.exec_module(validator)


class MarkdownTargetTests(unittest.TestCase):
    def test_returns_relative_target(self) -> None:
        self.assertEqual("evidence/result.json", validator.local_target("evidence/result.json"))

    def test_decodes_and_strips_fragment(self) -> None:
        self.assertEqual("case study/result.md", validator.local_target("case%20study/result.md#summary"))

    def test_strips_optional_link_title(self) -> None:
        self.assertEqual("result.md", validator.local_target('result.md "Report"'))

    def test_ignores_non_file_targets(self) -> None:
        for target in ("#results", "https://github.com/", "http://example.com", "mailto:test@example.com"):
            with self.subTest(target=target):
                self.assertIsNone(validator.local_target(target))


class IdentifierTests(unittest.TestCase):
    def test_splits_traceability_ids(self) -> None:
        self.assertEqual(["TC-001", "TC-002", "TC-003"], validator.split_test_ids("TC-001; TC-002, TC-003"))

    def test_identifier_patterns_are_strict(self) -> None:
        self.assertIsNotNone(validator.TEST_ID.fullmatch("TC-030"))
        self.assertIsNone(validator.TEST_ID.fullmatch("TC-30"))
        self.assertIsNotNone(validator.REQUIREMENT_ID.fullmatch("REQ-25"))
        self.assertIsNone(validator.REQUIREMENT_ID.fullmatch("REQ-025"))


if __name__ == "__main__":
    unittest.main()
