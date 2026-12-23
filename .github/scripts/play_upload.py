#!/usr/bin/env python3
"""Uploads an app bundle to Google Play and sends the release for review,
like fastlane supply: new edit → upload bundle → set the track's release
(full rollout, release notes per language) → commit.

Usage: play_upload.py <package> <aab> <track> <release-notes-dir>
       play_upload.py --check-notes <release-notes-dir>
  track: internal | alpha (closed testing) | production
  An app never published yet only takes draft releases: the release is then
  saved as a draft and has to be sent for review in Play Console.
  release-notes-dir: one <language>.txt per Play language in LANGUAGES
  (en-US.txt, vi.txt...). Notes go only to the languages the store listing
  has (others are skipped with a warning), so a file can be added before its
  language is added in Play Console.
Env:   PLAY_SERVICE_ACCOUNT_JSON (service account invited in Play Console)
       IN_APP_UPDATE_PRIORITY (optional, 0-5, default 0): the app asks players
       on an older version to update; 4 or more makes the update immediate
       (Play blocks the game until it is installed), see lib/update/.
"""

import json
import os
import sys
import urllib.error
import urllib.request
from pathlib import Path

from google_token import access_token

API = "https://androidpublisher.googleapis.com/androidpublisher/v3/applications"
UPLOAD = "https://androidpublisher.googleapis.com/upload/androidpublisher/v3/applications"
SCOPE = "https://www.googleapis.com/auth/androidpublisher"
NOTES_LIMIT = 500

# The app's 15 languages as Play language codes; each needs a notes file.
LANGUAGES = [
    "en-US", "vi", "es-ES", "pt-BR", "fr-FR", "de-DE", "it-IT", "ru-RU",
    "tr-TR", "id", "th", "ja-JP", "ko-KR", "zh-CN", "zh-TW",
]

# Listing languages with no file of their own use another language's notes.
FALLBACK = {"es-419": "es-ES", "es-US": "es-ES", "pt-PT": "pt-BR", "zh-HK": "zh-TW"}


def release_notes(directory: Path) -> list:
    notes = []
    for path in sorted(directory.glob("*.txt")):
        text = path.read_text(encoding="utf-8").strip()
        if not text:
            sys.exit(f"::error::{path} is empty")
        if len(text) > NOTES_LIMIT:
            sys.exit(f"::error::{path} has {len(text)} characters (Play allows {NOTES_LIMIT})")
        notes.append({"language": path.stem, "text": text})
    missing = sorted(set(LANGUAGES) - {note["language"] for note in notes})
    if missing:
        sys.exit(f"::error::No release notes for {', '.join(missing)} in {directory}")
    return notes


def notes_for_listing(notes: list, listed: list) -> list:
    """[notes] for the languages in [listed] (the store listing), with
    FALLBACK for listed languages that have no file; warns about the rest."""
    by_language = {note["language"]: note["text"] for note in notes}
    result = []
    for language in listed:
        text = by_language.get(language) or by_language.get(FALLBACK.get(language, ""))
        if text:
            result.append({"language": language, "text": text})
    for language in sorted(set(by_language) - set(listed)):
        print(f"::warning::Release notes for {language} skipped: "
              "the store listing has no such language yet (add it in Play Console)")
    if not result:
        sys.exit("::error::No release notes match a store listing language")
    return result


class Play:
    def __init__(self, package: str, token: str):
        self.package = package
        self.token = token

    def call(self, method: str, url: str, body=None, content_type="application/json"):
        result, error = self.try_call(method, url, body, content_type)
        if error:
            sys.exit(f"::error::Play API {method} {url.split('?')[0]}: {error}")
        return result

    def try_call(self, method: str, url: str, body=None, content_type="application/json"):
        """(response, None) on success, (None, "<code> <body>") on an HTTP error."""
        # Google answers 411 to a POST without a body: send an empty one.
        data = json.dumps(body).encode() if isinstance(body, dict) else body or b""
        request = urllib.request.Request(url, data=data, method=method, headers={
            "Authorization": f"Bearer {self.token}", "Content-Type": content_type})
        try:
            with urllib.request.urlopen(request, timeout=600) as response:
                raw = response.read()
        except urllib.error.HTTPError as error:
            return None, f"{error.code} {error.read().decode(errors='replace')}"
        return (json.loads(raw) if raw else {}), None

    def publish(self, aab: Path, track: str, notes: list, priority: int = 0) -> None:
        base = f"{API}/{self.package}/edits"
        edit = self.call("POST", base, {})["id"]
        listings = self.call("GET", f"{base}/{edit}/listings").get("listings", [])
        notes = notes_for_listing(notes, [listing["language"] for listing in listings])
        bundle = self.call(
            "POST", f"{UPLOAD}/{self.package}/edits/{edit}/bundles?uploadType=media",
            aab.read_bytes(), "application/octet-stream")
        version_code = str(bundle["versionCode"])
        print(f"Uploaded bundle {version_code}")
        status = self.set_release(f"{base}/{edit}/tracks/{track}", version_code, notes, priority)
        self.call("POST", f"{base}/{edit}:commit")
        done = ("sent for review" if status == "completed" else
                "saved as a draft: send it for review in Play Console")
        print(f"Committed: {version_code} on track {track}, {done} "
              f"(notes in {', '.join(note['language'] for note in notes)})")

    def set_release(self, url: str, version_code: str, notes: list, priority: int) -> str:
        """Puts the release on the track as completed (full rollout). An app
        never published yet (draft app) only takes draft releases: falls back
        to a draft, which the owner sends for review in Play Console.
        Returns the status used."""
        track = url.rsplit("/", 1)[1]
        for status in ("completed", "draft"):
            _, error = self.try_call("PUT", url, {
                "track": track,
                "releases": [{"versionCodes": [version_code], "status": status,
                              "releaseNotes": notes, "inAppUpdatePriority": priority}],
            })
            if not error:
                return status
            if status == "draft" or "draft app" not in error.lower():
                sys.exit(f"::error::Play API PUT {url}: {error}")
            print("::warning::The app is not published yet (draft app): "
                  "saving the release as a draft")
        return "draft"


def update_priority(raw: str) -> int:
    """IN_APP_UPDATE_PRIORITY as Play takes it: a whole number 0-5."""
    if raw.strip() == "":
        return 0
    if not raw.strip().isdigit() or int(raw) > 5:
        sys.exit(f"::error::IN_APP_UPDATE_PRIORITY must be 0-5, got {raw!r}")
    return int(raw)


def main() -> None:
    if sys.argv[1] == "--check-notes":
        for note in release_notes(Path(sys.argv[2])):
            print(f"{note['language']}: {len(note['text'])} characters")
        return
    package, aab, track, notes_dir = sys.argv[1:5]
    if track not in ("internal", "alpha", "production"):
        sys.exit(f"::error::Unknown track {track}")
    notes = release_notes(Path(notes_dir))
    priority = update_priority(os.environ.get("IN_APP_UPDATE_PRIORITY", ""))
    account = json.loads(os.environ["PLAY_SERVICE_ACCOUNT_JSON"])
    Play(package, access_token(account, SCOPE)).publish(Path(aab), track, notes, priority)


if __name__ == "__main__":
    main()
