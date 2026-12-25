import math
from PIL import Image, ImageDraw, ImageFilter
import numpy as np

COLS, ROWS = 72, 72
CELL_W, CELL_H = 10, 18
W, H = COLS * CELL_W, ROWS * CELL_H

shape = Image.new("L", (W, H), 0)
d = ImageDraw.Draw(shape)
cx = W // 2

hood_top = int(H * 0.05)
hood_w = int(W * 0.385)
hood_dome_bottom = hood_top + hood_w * 2
d.pieslice([cx - hood_w, hood_top, cx + hood_w, hood_dome_bottom], 180, 360, fill=255)
hood_bottom = int(H * 0.49)
d.rectangle([cx - hood_w, hood_top + hood_w, cx + hood_w, hood_bottom], fill=255)

sh_top = int(H * 0.44)
sh_bottom = H
top_half = int(W * 0.30)
mid_half = int(W * 0.40)
bot_half = int(W * 0.46)
d.polygon([
    (cx - top_half, sh_top), (cx + top_half, sh_top),
    (cx + mid_half, int(H*0.65)), (cx + bot_half, sh_bottom),
    (cx - bot_half, sh_bottom), (cx - mid_half, int(H*0.65)),
], fill=255)

shape = shape.filter(ImageFilter.GaussianBlur(3))

face_cx, face_cy = cx, int(H * 0.30)
face_w, face_h = int(W * 0.235), int(H * 0.175)
face_mask = Image.new("L", (W, H), 0)
fd = ImageDraw.Draw(face_mask)
fd.ellipse([face_cx - face_w, face_cy - face_h, face_cx + face_w, face_cy + face_h], fill=255)
face_mask = face_mask.filter(ImageFilter.GaussianBlur(2))

photo = Image.open("/mnt/user-data/uploads/1000126194.png").convert("RGB")
pw, ph = photo.size
box_w, box_h = int(face_w * 2.05), int(face_h * 2.05)
scale = max(box_w / pw, box_h / ph)
new_w, new_h = int(pw * scale), int(ph * scale)
photo_r = photo.resize((new_w, new_h), Image.LANCZOS)
left = (new_w - box_w) // 2
top = max(0, int((new_h - box_h) * 0.12))
photo_c = photo_r.crop((left, top, left + box_w, top + box_h))
photo_canvas = Image.new("RGB", (W, H), (0, 0, 0))
photo_canvas.paste(photo_c, (face_cx - box_w//2, face_cy - box_h//2))

outline = shape.filter(ImageFilter.MaxFilter(9)).point(lambda p: 255 if p > 20 else 0)
inner = shape.filter(ImageFilter.MinFilter(9))
shape_a = np.array(shape, dtype=np.float32) / 255.0
inner_a = np.array(inner, dtype=np.float32) / 255.0
edge_a = np.clip(shape_a - inner_a, 0, 1)
face_a = np.array(face_mask, dtype=np.float32) / 255.0
photo_rgb = np.array(photo_canvas, dtype=np.float32)

np.save("/home/claude/banner/shape_a.npy", shape_a)
np.save("/home/claude/banner/edge_a.npy", edge_a)
np.save("/home/claude/banner/face_a.npy", face_a)
np.save("/home/claude/banner/photo_rgb.npy", photo_rgb)
print("done", W, H, COLS, ROWS)
