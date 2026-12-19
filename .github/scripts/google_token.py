"""OAuth access token for a Google service account, standard library only
(signs the JWT with openssl), so CI runners need no pip install."""

import base64
import json
import subprocess
import tempfile
import time
import urllib.parse
import urllib.request


def _b64url(data: bytes) -> str:
    return base64.urlsafe_b64encode(data).rstrip(b"=").decode()


def access_token(account: dict, scope: str) -> str:
    now = int(time.time())
    header = _b64url(json.dumps({"alg": "RS256", "typ": "JWT"}).encode())
    claims = _b64url(json.dumps({
        "iss": account["client_email"], "scope": scope,
        "aud": account["token_uri"], "iat": now, "exp": now + 3600,
    }).encode())
    unsigned = f"{header}.{claims}"
    with tempfile.NamedTemporaryFile("w", suffix=".pem") as key:
        key.write(account["private_key"])
        key.flush()
        signature = subprocess.run(
            ["openssl", "dgst", "-sha256", "-sign", key.name],
            input=unsigned.encode(), check=True, capture_output=True,
        ).stdout
    body = urllib.parse.urlencode({
        "grant_type": "urn:ietf:params:oauth:grant-type:jwt-bearer",
        "assertion": f"{unsigned}.{_b64url(signature)}",
    }).encode()
    with urllib.request.urlopen(account["token_uri"], body) as response:
        return json.load(response)["access_token"]
