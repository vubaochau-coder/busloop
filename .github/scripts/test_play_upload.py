"""Tests for play_upload.py: python3 -m unittest discover -s .github/scripts"""

import tempfile
import unittest
from contextlib import redirect_stdout
from io import StringIO
from pathlib import Path

from play_upload import LANGUAGES, Play, notes_for_listing, release_notes, update_priority


class ReleaseNotesTest(unittest.TestCase):
    def write(self, directory: Path, languages, text="• Fixes."):
        for language in languages:
            (directory / f"{language}.txt").write_text(text, encoding="utf-8")

    def test_reads_one_note_per_language(self):
        with tempfile.TemporaryDirectory() as tmp:
            self.write(Path(tmp), LANGUAGES)
            notes = release_notes(Path(tmp))
        self.assertEqual(sorted(n["language"] for n in notes), sorted(LANGUAGES))

    def test_a_missing_language_fails(self):
        with tempfile.TemporaryDirectory() as tmp:
            self.write(Path(tmp), [l for l in LANGUAGES if l != "ja-JP"])
            with self.assertRaises(SystemExit) as error:
                release_notes(Path(tmp))
        self.assertIn("ja-JP", str(error.exception))

    def test_too_long_fails(self):
        with tempfile.TemporaryDirectory() as tmp:
            self.write(Path(tmp), LANGUAGES, "x" * 501)
            with self.assertRaises(SystemExit):
                release_notes(Path(tmp))


class NotesForListingTest(unittest.TestCase):
    notes = [{"language": l, "text": f"text {l}"} for l in ("en-US", "vi", "es-ES", "ja-JP")]

    def test_keeps_only_listed_languages(self):
        with redirect_stdout(StringIO()) as out:
            result = notes_for_listing(self.notes, ["en-US", "vi"])
        self.assertEqual(result, [{"language": "en-US", "text": "text en-US"},
                                  {"language": "vi", "text": "text vi"}])
        self.assertIn("es-ES", out.getvalue())
        self.assertIn("ja-JP", out.getvalue())

    def test_latin_american_spanish_uses_the_spanish_notes(self):
        with redirect_stdout(StringIO()):
            result = notes_for_listing(self.notes, ["en-US", "es-419", "es-ES"])
        self.assertIn({"language": "es-419", "text": "text es-ES"}, result)

    def test_no_match_fails(self):
        with redirect_stdout(StringIO()), self.assertRaises(SystemExit):
            notes_for_listing(self.notes, ["fr-FR"])


class UpdatePriorityTest(unittest.TestCase):
    def test_empty_is_zero(self):
        self.assertEqual(update_priority(""), 0)

    def test_reads_zero_to_five(self):
        self.assertEqual(update_priority("4"), 4)

    def test_out_of_range_fails(self):
        for raw in ("6", "-1", "high"):
            with self.assertRaises(SystemExit):
                update_priority(raw)


class FakePlay(Play):
    """Answers PUT with the queued errors (None = success), records bodies."""

    def __init__(self, errors):
        super().__init__("com.example", "token")
        self.errors = list(errors)
        self.statuses = []

    def try_call(self, method, url, body=None, content_type="application/json"):
        self.statuses.append(body["releases"][0]["status"])
        return {}, self.errors.pop(0)


class SetReleaseTest(unittest.TestCase):
    URL = "https://example/edits/1/tracks/alpha"

    def set_release(self, play):
        with redirect_stdout(StringIO()):
            return play.set_release(self.URL, "4", [], 0)

    def test_published_app_gets_a_completed_release(self):
        play = FakePlay([None])
        self.assertEqual(self.set_release(play), "completed")
        self.assertEqual(play.statuses, ["completed"])

    def test_draft_app_falls_back_to_a_draft_release(self):
        error = '400 {"message": "Only releases with status draft may be created on draft app."}'
        play = FakePlay([error, None])
        self.assertEqual(self.set_release(play), "draft")
        self.assertEqual(play.statuses, ["completed", "draft"])

    def test_other_errors_fail(self):
        play = FakePlay(["403 The caller does not have permission"])
        with self.assertRaises(SystemExit):
            self.set_release(play)
        self.assertEqual(play.statuses, ["completed"])


if __name__ == "__main__":
    unittest.main()
