"""Smoke tests for the Gloss executable."""

import json
import re
import subprocess
import tempfile
import unittest
from pathlib import Path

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
            check=False,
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
                "create",
                "compound",
                "member",
                entry="parts: [user]\nmeaning: A member\n",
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
                "update",
                "atom",
                "user",
                entry="kind: noun\nmeaning: An account holder\n",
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
                        "glossary",
                        action,
                        "--glossary",
                        path,
                        "atom",
                        "user",
                        entry=entry,
                    )
                    self.assertEqual(result.returncode, 1, result.stderr)
                    self.assertEqual(result.stdout, "")
                    self.assertIn(message, result.stderr)
                    self.assertEqual(path.read_bytes(), original)
            result = self.invoke("validate", "--glossary", path)
            self.assertEqual(result.returncode, 0, result.stderr)

    def test_glossary_json_round_trip_keeps_yaml_storage(self):
        with tempfile.TemporaryDirectory() as directory:
            path = Path(directory) / "glossary.yaml"

            def glossary(action, *args, entry=None):
                result = self.invoke(
                    "glossary", action, "--glossary", path, *args, entry=entry
                )
                self.assertEqual(result.returncode, 0, result.stderr)
                return result.stdout

            atom = {"kind": "noun", "meaning": "123", "deprecated": False}
            self.assertEqual(
                glossary(
                    "create",
                    "--input-format",
                    "json",
                    "atom",
                    "user",
                    entry=json.dumps(atom),
                ),
                "",
            )
            self.assertTrue(path.read_text().startswith("atoms:\n"))
            self.assertEqual(
                json.loads(glossary("get", "--json", "atom", "user")), atom
            )
            self.assertEqual(glossary("list", "--json", "concept"), "[]\n")
            glossary(
                "create",
                "--input-format",
                "yaml",
                "atom",
                "account",
                entry="kind: noun\nmeaning: A customer record\n",
            )
            self.assertEqual(
                json.loads(glossary("list", "--json", "atom")), ["account", "user"]
            )
            atom["meaning"] = "A person\nwith access"
            atom["topics"] = ["product", "accounts"]
            self.assertEqual(
                glossary(
                    "update",
                    "--input-format",
                    "json",
                    "atom",
                    "user",
                    entry=json.dumps(atom),
                ),
                "",
            )
            self.assertEqual(
                json.loads(glossary("get", "--json", "atom", "user")), atom
            )
            self.assertEqual(glossary("list", "atom"), "account\nuser\n")

    def test_rejected_json_glossary_updates_preserve_original_bytes(self):
        with tempfile.TemporaryDirectory() as directory:
            path = Path(directory) / "glossary.yaml"
            original = b"atoms:\n  user: {kind: noun, meaning: Person}\n"
            path.write_bytes(original)
            invalid_entries = (
                (2, '{"kind":', "invalid JSON"),
                (2, "kind: noun\nmeaning: Person", "invalid JSON"),
                (2, "[]", "expected a JSON object"),
                (2, "{} {}", "invalid JSON"),
                (2, r'{"meaning":"One","meani\u006eg":"Two"}', "duplicate key"),
                (2, '{"topics":[{"value": 1, "value": 2}]}', "duplicate key"),
                (1, '{"kind":"noun","meaning":123}', "nonblank string"),
                (
                    1,
                    '{"kind":"noun","meaning":"123","deprecated":"false"}',
                    "invalid deprecated",
                ),
            )
            for status, entry, message in invalid_entries:
                with self.subTest(entry=entry):
                    result = self.invoke(
                        "glossary",
                        "update",
                        "--glossary",
                        path,
                        "--input-format",
                        "json",
                        "atom",
                        "user",
                        entry=entry,
                    )
                    self.assertEqual(result.returncode, status, result.stderr)
                    self.assertEqual(result.stdout, "")
                    self.assertIn(message, result.stderr)
                    self.assertEqual(path.read_bytes(), original)

    def test_lookup_project_and_topic(self):
        fixture = ROOT / "e2e" / "fixtures" / "scoped-glossary.yaml"
        with tempfile.TemporaryDirectory() as directory:
            project = Path(directory) / "toolbox"
            project.mkdir()
            (project / "glossary.yaml").write_bytes(fixture.read_bytes())
            child = project / "child"
            child.mkdir()

            def lookup(*args, status=0, cwd=project):
                result = self.invoke(*args, cwd=cwd)
                self.assertEqual(result.returncode, status, result.stderr)
                if status:
                    self.assertEqual(result.stdout, "")
                else:
                    self.assertEqual(result.stderr, "")
                return result

            self.assertEqual(
                lookup("resolve", "  Authenticated  USER ").stdout, "current_user\n"
            )
            self.assertEqual(
                lookup("resolve", "runner", "--topic", "tooling").stdout,
                "task_runner\n",
            )
            self.assertIn(
                "Tool that runs a project task.",
                lookup("explain", "task_runner", "--topic", "tooling").stdout,
            )
            self.assertIn("ambiguous", lookup("resolve", "runner", status=1).stderr)
            self.assertIn(
                "glossary.yaml", lookup("resolve", "runner", status=1, cwd=child).stderr
            )
            result = lookup(
                "resolve",
                "runner",
                "--glossary",
                "../glossary.yaml",
                "--topic",
                "tooling",
                status=1,
                cwd=child,
            )
            self.assertIn("no visible concept", result.stderr)
            self.assertNotIn("task_runner", result.stderr)
            self.assertEqual(
                lookup(
                    "resolve",
                    "--project=toolbox",
                    "runner",
                    "--glossary=../glossary.yaml",
                    "--topic=tooling",
                    cwd=child,
                ).stdout,
                "task_runner\n",
            )
            visible = lookup("explain", "current_user").stdout
            self.assertIn("User in the active session", visible)
            limited = lookup("explain", "current_user", "--project", "other").stdout
            self.assertNotIn("User in the active session", limited)
            self.assertLess(limited.index("member:"), limited.index("user: A user"))
            lookup("explain", "current_user", "--topic", "tooling", status=1)
            lookup("explain", "authenticated user", status=1)

            with (project / "glossary.yaml").open("a", encoding="utf-8") as glossary:
                glossary.write(
                    "  invalid:\n    meaning: Out-of-project entry\n"
                    "    projects: [other]\n    preferred_expressions: [absent]\n"
                )
            for args in (("validate",), ("resolve", "current_user")):
                self.assertIn("unknown expression", lookup(*args, status=1).stderr)

    def test_lookup_invalid_usage(self):
        for args in (
            ("resolve",),
            ("resolve", "one", "two"),
            ("resolve", "runner", "--topic", "tooling", "--topic=product"),
            ("resolve", "--project", "--topic", "product", "runner"),
            ("explain", "runner", "--unknown"),
            ("explain", "--topic=", "runner"),
        ):
            with self.subTest(args=args):
                result = self.invoke(*args)
                self.assertEqual(result.returncode, 2, result.stderr)
                self.assertEqual(result.stdout, "")
                self.assertTrue(result.stderr)

    def test_root_help(self):
        for args in ((), ("--help",)):
            with self.subTest(args=args):
                result = self.invoke(*args)
                self.assertEqual(result.returncode, 0)
                self.assertEqual(result.stderr, "")
                self.assertIn("gh chish-chosh-gloss [command]", result.stdout)
                self.assertIn("Planned commands:", result.stdout)
                self.assertIn("advise-batch", result.stdout)

    def test_version_matches_release_config(self):
        config = (ROOT / ".gh-flarebyte.cue").read_text(encoding="utf-8")
        release = config.split("\nrelease:", 1)[1].split("\n}", 1)[0]
        match = re.search(r'^\s*version:\s*"([^"]+)"', release, re.MULTILINE)
        self.assertIsNotNone(match, "Flarebyte release version is missing")
        version = match.group(1)
        result = self.invoke("--version")
        self.assertEqual(result.returncode, 0)
        self.assertEqual(result.stderr, "")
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
