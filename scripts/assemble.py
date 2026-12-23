#!/usr/bin/env python3
"""Root index.html ko www/index.html me copy karta hai (Capacitor webDir = www).
App ek hi self-contained file hai, koi CDN nahi, offline chalti hai."""
import pathlib, shutil
root = pathlib.Path(__file__).resolve().parent.parent
www = root / "www"
www.mkdir(exist_ok=True)
shutil.copyfile(root / "index.html", www / "index.html")
print("www/index.html tayyar:", (www / "index.html").stat().st_size, "bytes")
