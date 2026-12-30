"""tools/update.py with a project, a submodule and releases made for the test. `python -m unittest discover tests`"""
import json
import subprocess
import sys
import tempfile
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "tools"))
import update


def git(root, *args):
    return subprocess.run(["git", "-C", str(root), "-c", "user.name=t", "-c", "user.email=t@example.com", "-c", "commit.gpgsign=false", "-c", "tag.gpgsign=false", *args],
                          check=True, capture_output=True, text=True).stdout


class Update(unittest.TestCase):
    def setUp(self):
        self.folder = tempfile.TemporaryDirectory()
        self.addCleanup(self.folder.cleanup)
        self.origin, self.style = Path(self.folder.name) / "origin", Path(self.folder.name) / "style"
        self.origin.mkdir()
        git(self.origin, "init", "-q", "-b", "main")
        self.release("1.0.0")
        git(self.folder.name, "clone", "-q", str(self.origin), str(self.style))

    def release(self, version):
        (self.origin / "package.json").write_text(json.dumps({"version": version}))
        git(self.origin, "add", "-A")
        git(self.origin, "commit", "-q", "-m", version)
        git(self.origin, "tag", f"v{version}")

    def test_the_newest_release_is_taken_and_not_main(self):
        self.release("1.2.0")
        self.release("1.10.0")
        (self.origin / "package.json").write_text(json.dumps({"version": "1.11.0"}))
        git(self.origin, "commit", "-aqm", "not released")
        self.assertIn("1.0.0 -> 1.10.0", update.update(root=self.style))
        self.assertEqual(update.current(self.style), (1, 10, 0))
        self.assertIn("stays", update.update(root=self.style))

    def test_a_release_that_removed_names_waits_for_a_person(self):
        self.release("1.1.0")
        self.release("2.0.0")
        self.assertIn("2.0.0 exists too", update.update(root=self.style))
        self.assertEqual(update.current(self.style), (1, 1, 0))
        update.update(major=True, root=self.style)
        self.assertEqual(update.current(self.style), (2, 0, 0))

    def test_never_back(self):
        self.release("1.1.0")
        update.update(root=self.style)
        git(self.origin, "tag", "-d", "v1.1.0")
        self.assertIn("stays", update.update(root=self.style))
        self.assertEqual(update.current(self.style), (1, 1, 0))

    def test_check_changes_nothing(self):
        self.release("1.1.0")
        self.assertIn("would become 1.1.0", update.update(check=True, root=self.style))
        self.assertEqual(update.current(self.style), (1, 0, 0))

    def test_changes_of_its_own_are_kept(self):
        self.release("1.1.0")
        (self.style / "package.json").write_text(json.dumps({"version": "1.0.0", "mine": 1}))
        with self.assertRaises(update.Failed):
            update.update(root=self.style)
        self.assertIn("mine", (self.style / "package.json").read_text())

    def test_without_the_network_it_says_so(self):
        git(self.style, "remote", "set-url", "origin", str(self.origin) + "-gone")
        with self.assertRaises(update.Failed):
            update.update(root=self.style)


if __name__ == "__main__":
    unittest.main()
