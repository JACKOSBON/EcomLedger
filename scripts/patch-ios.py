#!/usr/bin/env python3
"""cap add ios ke baad chalao: app ka naam + icon set karta hai."""
import json, pathlib, plistlib, shutil, sys

root = pathlib.Path(__file__).resolve().parent.parent
plist_path = root / "ios/App/App/Info.plist"
if not plist_path.exists():
    sys.exit(f"Info.plist nahi mili: {plist_path} (pehle npx cap add ios chalao)")

with plist_path.open("rb") as f:
    plist = plistlib.load(f)
plist["CFBundleDisplayName"] = "EcomLedger"
with plist_path.open("wb") as f:
    plistlib.dump(plist, f)
print("Info.plist: naam EcomLedger set ho gaya")

icon_src = root / "resources/icon-1024.png"
iconset = root / "ios/App/App/Assets.xcassets/AppIcon.appiconset"
if icon_src.exists() and iconset.exists():
    shutil.copy(icon_src, iconset / "icon-1024.png")
    contents = {
        "images": [{"filename": "icon-1024.png", "idiom": "universal",
                    "platform": "ios", "size": "1024x1024"}],
        "info": {"author": "xcode", "version": 1},
    }
    (iconset / "Contents.json").write_text(json.dumps(contents, indent=2))
    print("App icon set ho gaya (1024x1024)")
else:
    print("Icon skip: resources/icon-1024.png ya AppIcon.appiconset nahi mila")
