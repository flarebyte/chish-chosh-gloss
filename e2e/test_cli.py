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

    def invoke(self, *args, cwd=None, entry=None):
        return subprocess.run(
            [self.binary, *args],
            capture_output=True,
            cwd=cwd,
            input=entry,
            text=True,
            timeout=15,
        )

    def test_glossary_crud(self):
        with tempfile.TemporaryDirectory() as directory:

            def glossary(*args, entry=None):
                result = self.invoke("glossary", *args, cwd=directory, entry=entry)
                self.assertEqual(result.returncode, 0, result.stderr)
                return result.stdout

            glossary("create", "atom", "user", entry="kind: noun\nmeaning: A user\n")
            glossary(
                "create", "compound", "member", entry="parts: [user]\nmeaning: A member\n"
            )
            glossary(
                "create",
                "expression",
                "member_name",
                entry=(
                    "parts: [member]\npattern: [compound]\nmeaning: A member\n"
                    "allowed_surfaces: ['ts:function']\n"
                ),
            )
            glossary(
                "create",
                "concept",
                "person",
                entry="meaning: A person\npreferred_expressions: [member_name]\n",
            )
            self.assertEqual(glossary("list", "atom"), "user\n")
            self.assertIn("meaning: A user", glossary("get", "atom", "user"))
            glossary(
                "update", "atom", "user", entry="kind: noun\nmeaning: An account holder\n"
            )
            self.assertIn("meaning: An account holder", glossary("get", "atom", "user"))
            glossary("update", "concept", "person", entry="meaning: A person\n")
            glossary("delete", "expression", "member_name")
            glossary("delete", "compound", "member")
            glossary("delete", "atom", "user")
            self.assertEqual(glossary("list", "atom"), "")
            self.assertEqual(glossary("list", "concept"), "person\n")

    def test_rejected_glossary_edits_preserve_original_bytes(self):
        with tempfile.TemporaryDirectory() as directory:
            path = Path(directory) / "shared.yaml"
            original = (
                b"# Keep this glossary\natoms:\n  user: {kind: noun, meaning: Person}\n"
                b"compounds:\n  member: {parts: [user], meaning: Member}\n"
            )
            path.write_bytes(original)
            attempts = (
                ("delete", None, 'unknown part "user"'),
                ("create", "kind: noun\nmeaning: Other\n", "already exists"),
                ("update", "meaning: Missing kind\n", 'missing required field "kind"'),
                ("update", "meaning: One\nmeaning: Two\n", 'duplicate key "meaning"'),
            )
            for action, entry, message in attempts:
                with self.subTest(action=action, message=message):
                    result = self.invoke(
                        "glossary", action, "--glossary", path, "atom", "user", entry=entry
                    )
                    self.assertEqual(result.returncode, 1, result.stderr)
                    self.assertEqual(result.stdout, "")
                    self.assertIn(message, result.stderr)
                    self.assertEqual(path.read_bytes(), original)
            result = self.invoke("validate", "--glossary", path)
            self.assertEqual(result.returncode, 0, result.stderr)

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
