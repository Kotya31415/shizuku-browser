#!/usr/bin/env python3
"""Print the latest Firefox ESR version from Mozilla's product API.

Used by CI to detect new ESR point releases so the patch queue can be
re-applied and rebuilt automatically.
"""
import json
import sys
import urllib.request

URL = "https://product-details.mozilla.org/1.0/firefox_versions.json"


def main():
    with urllib.request.urlopen(URL, timeout=30) as r:
        data = json.load(r)
    esr = data.get("FIREFOX_ESR")
    if not esr:
        print("FIREFOX_ESR not found in product-details", file=sys.stderr)
        return 1
    print(esr)
    return 0


if __name__ == "__main__":
    sys.exit(main())
