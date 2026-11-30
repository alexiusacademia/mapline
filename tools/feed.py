#!/usr/bin/env python3
# Puts one system's newest release into the release feed, keeping the
# other system's entry as it is. The feed is what the website's
# download buttons read.
#
#   tools/feed.py <feed.json> <system> <version> <url> <installer file> [notes url] [deb url] [deb file]
#
# <system> is macos, windows, linux or linuxArm. For Linux the installer is
# the AppImage (what the updater swaps in); its .deb goes beside it, for
# the website's download buttons.
#
# Author: Alexius Academia
# Date: 2026-11-30
import hashlib, json, os, sys

feed_path, system, version, url, installer = sys.argv[1:6]
notes = sys.argv[6] if len(sys.argv) > 6 else ""
empty = {"version": "", "url": "", "sha256": "", "size": 0, "notes": ""}
feed = {"macos": dict(empty), "windows": dict(empty), "linux": dict(empty), "linuxArm": dict(empty)}
if os.path.exists(feed_path):
    try:
        feed.update(json.load(open(feed_path)))
    except ValueError:
        pass
digest = hashlib.sha256(open(installer, "rb").read()).hexdigest()
feed[system] = {"version": version, "url": url, "sha256": digest,
                "size": os.path.getsize(installer), "notes": notes}
if len(sys.argv) > 8:
    deb_url, deb_file = sys.argv[7], sys.argv[8]
    feed[system]["deb"] = deb_url
    feed[system]["debSha256"] = hashlib.sha256(open(deb_file, "rb").read()).hexdigest()
    feed[system]["debSize"] = os.path.getsize(deb_file)
json.dump(feed, open(feed_path, "w"), indent=2)
open(feed_path, "a").write("\n")
print(f"{system}: {version}  {digest}")
