#!/usr/bin/env python3
"""cap add android ke baad chalao: app ka naam set karta hai.
Icon ke liye resources/icon-1024.png ko Android Studio / @capacitor/assets se
generate kar sakte ho; bina uske default icon aayega, app phir bhi chalegi."""
import pathlib, re, sys

root = pathlib.Path(__file__).resolve().parent.parent
strings = root / "android/app/src/main/res/values/strings.xml"
if not strings.exists():
    sys.exit(f"strings.xml nahi mili: {strings} (pehle npx cap add android chalao)")
text = strings.read_text(encoding="utf-8")
text = re.sub(r'(<string name="app_name">)[^<]*(</string>)', r"\g<1>EcomLedger\g<2>", text)
text = re.sub(r'(<string name="title_activity_main">)[^<]*(</string>)', r"\g<1>EcomLedger\g<2>", text)
strings.write_text(text, encoding="utf-8")
print("Android app naam EcomLedger set ho gaya")
