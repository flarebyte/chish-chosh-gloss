"""Smoke tests for the Gloss executable."""

from pathlib import Path
import subprocess
import tempfile
import unittest


ROOT = Path(__file__).resolve().parents[1]


class CLITest(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        directory = cls.enterClassContext(tempfile.TemporaryDirectory())
        cls.binary = Path(directory) / "gh-chish-chosh-gloss"
        subprocess.run(
            ["go", "build", "-o", cls.binary, "./cmd/gloss"],
            cwd=ROOT,
            check=True,
            timeout=120,
        )

    def invoke(self, *args):
        return subprocess.run(
            [self.binary, *args], capture_output=True, text=True, timeout=15
        )

    def test_root_help(self):
        for args in ((), ("--help",)):
            with self.subTest(args=args):
                result = self.invoke(*args)
                self.assertEqual(result.returncode, 0)
                self.assertEqual(result.stderr, "")
                self.assertIn("gh chish-chosh-gloss [command]", result.stdout)
                self.assertIn("Planned commands:", result.stdout)
                self.assertIn("advise-batch", result.stdout)

    def test_version_matches_release_manifest(self):
        manifest = (ROOT / "main.project.yaml").read_text(encoding="utf-8")
        version = manifest.split(":", 1)[1].strip()
        result = self.invoke("--version")
        self.assertEqual(result.returncode, 0)
        self.assertEqual(result.stderr, "")
        self.assertRegex(version, r"^\d+\.\d+\.\d+$")
        self.assertEqual(result.stdout, f"gh chish-chosh-gloss {version}\n")

    def test_planned_command_help(self):
        result = self.invoke("advise", "--help")
        self.assertEqual(result.returncode, 0)
        self.assertEqual(result.stderr, "")
        self.assertIn("gh chish-chosh-gloss advise <phrase>", result.stdout)

    def test_planned_command_fails_clearly(self):
        result = self.invoke("advise", "sample phrase")
        self.assertEqual(result.returncode, 1)
        self.assertEqual(result.stdout, "")
        self.assertIn("not implemented", result.stderr)

    def test_unknown_command(self):
        result = self.invoke("unknown")
        self.assertEqual(result.returncode, 2)
        self.assertEqual(result.stdout, "")
        self.assertIn('unknown command or flag "unknown"', result.stderr)


if __name__ == "__main__":
    unittest.main()
