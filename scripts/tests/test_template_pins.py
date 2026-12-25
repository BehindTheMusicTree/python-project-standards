"""Check that the template pins every github-workflows call to one release."""

from pathlib import Path
import re
import unittest


WORKFLOWS = Path(__file__).resolve().parents[2] / "template/.github/workflows"
CALL = re.compile(r"uses:\s*BehindTheMusicTree/github-workflows/\S+?@(\S+)(?:\s+#\s*(\S+))?")


class TemplatePinTests(unittest.TestCase):
    def test_every_call_uses_the_same_commit_and_version(self):
        pins = [pin for path in WORKFLOWS.iterdir() for pin in CALL.findall(path.read_text())]
        self.assertTrue(pins, "no github-workflows call found in the template")
        for ref, version in pins:
            self.assertRegex(ref, r"^[0-9a-f]{40}$")
            self.assertRegex(version, r"^v\d+\.\d+\.\d+$", f"version comment of {ref}")
        self.assertEqual(len(set(pins)), 1, sorted(set(pins)))


if __name__ == "__main__":
    unittest.main()
