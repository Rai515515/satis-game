#!/usr/bin/env python3
"""Small downloads: makes every model import without spare detail levels and every texture lossy.
Run after adding .glb files and importing once, then import again."""
import re, pathlib
for f in pathlib.Path("assets/models").glob("*.import"):
    s = old = f.read_text()
    if f.name.endswith(".glb.import"):
        s = s.replace("generate_lods=true", "generate_lods=false").replace("create_shadow_meshes=true", "create_shadow_meshes=false").replace("ensure_tangents=true", "ensure_tangents=false")
    elif f.name.endswith(".jpg.import"):
        s = re.sub(r"compress/mode=\d", "compress/mode=1", s)
        s = re.sub(r"compress/lossy_quality=[\d.]+", "compress/lossy_quality=%s" % ("0.7" if f.name.startswith(("room_", "wall_")) else "0.8"), s)
        s = s.replace("detect_3d/compress_to=1", "detect_3d/compress_to=0")
    if s != old:
        f.write_text(s)
        print("fixed", f.name)
