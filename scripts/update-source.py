#!/usr/bin/env python3
"""Add a release to apps.json, the SideStore/AltStore source. Run by the Build IPA workflow on a v* tag.

usage: update-source.py <version> <build> <download-url> <size-bytes> <date YYYY-MM-DD> <tag>
"""
import json
import sys
from pathlib import Path

SOURCE = Path(__file__).resolve().parent.parent / "apps.json"


def add_version(source: dict, version: str, build: str, url: str, size: int, date: str, tag: str) -> dict:
    app = source["apps"][0]
    entry = {"version": version, "buildVersion": build, "date": date, "downloadURL": url, "size": size, "minOSVersion": "17.0",
             "localizedDescription": f"See https://github.com/Joshlucpoll/luna-fullscreen/releases/tag/{tag}"}
    # Newest first; a re-run for the same version replaces its entry instead of duplicating it.
    app["versions"] = [entry] + [v for v in app["versions"] if (v["version"], v["buildVersion"]) != (version, build)]
    return source


if __name__ == "__main__":
    if len(sys.argv) == 2 and sys.argv[1] == "--self-test":
        s = add_version({"apps": [{"versions": []}]}, "1.0", "1", "u1", 10, "2026-12-07", "v1.0.0")
        s = add_version(s, "1.1", "2", "u2", 20, "2026-12-08", "v1.1.0")
        s = add_version(s, "1.1", "2", "u3", 30, "2026-12-08", "v1.1.0")
        assert [v["downloadURL"] for v in s["apps"][0]["versions"]] == ["u3", "u1"], s
        assert s["apps"][0]["versions"][0]["localizedDescription"].endswith("/tag/v1.1.0"), s
        print("self-test ok")
        sys.exit(0)
    version, build, url, size, date, tag = sys.argv[1:7]
    source = add_version(json.loads(SOURCE.read_text()), version, build, url, int(size), date, tag)
    SOURCE.write_text(json.dumps(source, indent=2, ensure_ascii=False) + "\n")
    print(f"apps.json: added {version} ({build})")
