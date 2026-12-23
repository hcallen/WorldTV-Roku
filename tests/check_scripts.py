"""Checks of the shell scripts (deploy.sh, screenshot.sh), run by tests/run.py."""
from pathlib import Path
import os
import shutil
import subprocess
import tempfile

root = Path(__file__).resolve().parents[1]


def check_roku_login():
    """deploy.sh and screenshot.sh sign in through one helper (roku-env.sh), which hands curl the password on
    standard input with a quote or backslash escaped as curl's config format asks, and never as an argument
    (screenshot.sh once sent it unescaped: a password with a quote broke every screenshot)."""
    for name in ("deploy.sh", "screenshot.sh"):
        text = (root / name).read_text()
        assert "roku-env.sh" in text and "rokudev" not in text and "--digest" not in text, f"{name} signs in by itself"
    password = 'pa"ss\\wo rd$1'
    with tempfile.TemporaryDirectory() as folder:
        path = Path(folder)
        shutil.copy(root / "roku-env.sh", path)
        (path / ".env").write_text("ROKU_IP=192.0.2.1\nROKU_PASS='" + password + "'\n")
        # A stand-in for curl: keeps what it was given, so nothing is sent anywhere.
        fake = path / "bin"
        fake.mkdir()
        (fake / "curl").write_text('#!/bin/sh\ncat > "$OUT/stdin"\nprintf "%s\\n" "$@" > "$OUT/args"\n')
        (fake / "curl").chmod(0o755)
        env = dict(os.environ, PATH=f"{fake}:{os.environ['PATH']}", OUT=folder)
        env.pop("ROKU_IP", None)
        env.pop("ROKU_PASS", None)
        done = subprocess.run(["bash", "-c", 'source ./roku-env.sh && roku_curl -s "http://$ROKU_IP/x"'],
                              cwd=folder, env=env, capture_output=True, text=True)
        assert done.returncode == 0, done.stderr
        given = (path / "stdin").read_text()
        assert given == 'user = "rokudev:pa\\"ss\\\\wo rd$1"\n', f"curl's login line: {given!r}"
        args = (path / "args").read_text().split("\n")
        assert args[:4] == ["--digest", "-K", "-", "-s"] and "http://192.0.2.1/x" in args, f"curl's arguments: {args}"
        assert password not in "\n".join(args), "the password is an argument"


def check_release_pruning():
    """The release workflow keeps the newest three releases: after publishing it deletes the older ones with
    their tags (the owner's rule for every repository)."""
    text = (root / ".github/workflows/release.yml").read_text()
    publish = text.index("gh release create")
    prune = text.find("gh release delete", publish)
    assert prune > 0 and "--cleanup-tag" in text[prune:], "older releases and their tags are deleted after publishing"
    assert "reverse | .[3:]" in text[publish:prune], "the newest three are kept"


check_roku_login()
check_release_pruning()
