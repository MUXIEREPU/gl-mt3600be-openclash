"""Build the standalone router installer from reviewed source and pinned metadata."""
import json
import re
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]


def render():
    manifest = json.loads((ROOT / "manifest.json").read_text(encoding="utf-8"))
    rows, paths = [], []
    for package in manifest["packages"]:
        assert re.fullmatch(r"[a-z0-9.+-]+", package["name"])
        assert re.fullmatch(r"[a-zA-Z0-9.+_-]+", package["version"])
        assert re.fullmatch(r"[a-f0-9]{64}", package["sha256"])
        assert package["url"].startswith(("https://fw.gl-inet.com/", "https://github.com/"))
        assert not any(c in package["url"] for c in "'\"|\n ")
        rows.append("|".join(package[k] for k in ("name", "version", "sha256", "url")))
        for path in package["paths"]:
            assert path.startswith("/") and ".." not in path.split("/")
            assert re.fullmatch(r"/[a-zA-Z0-9_./+@-]+", path), path
            paths.append(package["name"] + "|" + path)
    core = manifest["core"]
    source = (ROOT / "src/install.sh.in").read_text(encoding="utf-8")
    for key, value in {"PACKAGES": "\n".join(rows), "PATHS": "\n".join(paths),
                       "CORE_URL": core["url"], "CORE_SHA": core["sha256"],
                       "CORE_BINARY_SHA": core["binary_sha256"]}.items():
        source = source.replace("@@" + key + "@@", value)
    assert "@@" not in source
    return source


if __name__ == "__main__":
    (ROOT / "install.sh").write_text(render(), encoding="utf-8", newline="\n")
