# -*- coding: utf-8 -*-
"""大黄设定图 -> 四方向行走帧 (256x256 透明 PNG)"""
import numpy as np
from PIL import Image, ImageFilter
from collections import deque
from pathlib import Path

SRC = Path(r"C:\Users\adoller\Documents\kimi\tasks\2026-09-13\12-14-29-739d17ae\素材\合格\主角\PC-01_大黄设定图.jpg")
OUT = SRC.parents[3] / "game" / "assets" / "player" / "dahuang"
OUT.mkdir(parents=True, exist_ok=True)

img = Image.open(SRC).convert("RGB")
W, H = img.size
arr = np.asarray(img).astype(np.int16)

# ---- 背景色: 四角 30x30 均值 ----
c = 30
corners = np.concatenate([
    arr[:c, :c].reshape(-1, 3), arr[:c, -c:].reshape(-1, 3),
    arr[-c:, :c].reshape(-1, 3), arr[-c:, -c:].reshape(-1, 3)])
BG = corners.mean(axis=0)
print("bg color:", BG)

THRESH = 42.0

def cutout(box):
    """边缘 flood-fill 去背, 返回裁剪后的 RGBA 图"""
    x0, y0, x1, y1 = box
    crop = arr[y0:y1, x0:x1]
    h, w = crop.shape[:2]
    dist = np.sqrt(((crop - BG) ** 2).sum(axis=2))
    cand = dist < THRESH                      # 候选背景
    # 从边缘 flood fill
    bgmask = np.zeros((h, w), bool)
    dq = deque()
    for x in range(w):
        for y in (0, h - 1):
            if cand[y, x] and not bgmask[y, x]:
                bgmask[y, x] = True; dq.append((y, x))
    for y in range(h):
        for x in (0, w - 1):
            if cand[y, x] and not bgmask[y, x]:
                bgmask[y, x] = True; dq.append((y, x))
    while dq:
        y, x = dq.popleft()
        for ny, nx in ((y-1,x),(y+1,x),(y,x-1),(y,x+1)):
            if 0 <= ny < h and 0 <= nx < w and cand[ny, nx] and not bgmask[ny, nx]:
                bgmask[ny, nx] = True; dq.append((ny, nx))
    alpha = np.where(bgmask, 0, 255).astype(np.uint8)
    # 前景连通域去噪: 删除 <200px 的碎点
    fg = alpha > 0
    lab = np.zeros((h, w), np.int32); nl = 0
    for sy in range(h):
        for sx in range(w):
            if fg[sy, sx] and lab[sy, sx] == 0:
                nl += 1; stack = [(sy, sx)]; lab[sy, sx] = nl; pts = []
                while stack:
                    y, x = stack.pop(); pts.append((y, x))
                    for ny, nx in ((y-1,x),(y+1,x),(y,x-1),(y,x+1)):
                        if 0 <= ny < h and 0 <= nx < w and fg[ny, nx] and lab[ny, nx] == 0:
                            lab[ny, nx] = nl; stack.append((ny, nx))
                if len(pts) < 200:
                    for y, x in pts: alpha[y, x] = 0
    a = Image.fromarray(alpha).filter(ImageFilter.GaussianBlur(0.8))
    rgba = np.dstack([crop.astype(np.uint8), np.asarray(a)])
    im = Image.fromarray(rgba, "RGBA")
    # 按 alpha 自动 trim
    bbox = im.getbbox()
    return im.crop(bbox)

# 裁剪框 (原图坐标, 含 padding, 由相对坐标换算后微调)
BOXES = {
    "front":       (110, 440, 490, 1160),    # ① 正面
    "back":        (530, 440, 850, 1160),    # ② 背面
    "side_left":   (860, 450, 1332, 1160),   # ③ 3/4 朝左
    "side_right":  (1335, 450, 1730, 1160),  # ④ 3/4 朝右
    "walk_left":   (100, 1430, 830, 2070),   # ⑤ 朝左走姿
    "walk_right":  (1000, 1400, 1650, 2080), # ⑥ 朝右走姿
}

dogs = {k: cutout(b) for k, b in BOXES.items()}
for k, d in dogs.items():
    print(k, d.size)

# ---- 缩放: 以正面站姿为基准, 狗高 190px, 全部用同一比例 ----
TARGET_H = 190
scale = TARGET_H / dogs["front"].height

CANVAS = 256
FEET_Y = 248

def compose(dog, squish=1.0):
    w = max(1, round(dog.width * scale))
    h = max(1, round(dog.height * scale * squish))
    d = dog.resize((w, h), Image.LANCZOS)
    canvas = Image.new("RGBA", (CANVAS, CANVAS), (0, 0, 0, 0))
    canvas.paste(d, ((CANVAS - w) // 2, FEET_Y - h), d)
    return canvas

jobs = [
    ("down_0", dogs["front"], 1.0), ("down_1", dogs["front"], 0.94),
    ("up_0", dogs["back"], 1.0),    ("up_1", dogs["back"], 0.94),
    ("left_0", dogs["walk_left"], 1.0),  ("left_1", dogs["walk_left"], 0.94),
    ("right_0", dogs["walk_right"], 1.0),("right_1", dogs["walk_right"], 0.94),
    ("side_left_stand", dogs["side_left"], 1.0),
    ("side_right_stand", dogs["side_right"], 1.0),
]
for name, dog, sq in jobs:
    p = OUT / f"{name}.png"
    compose(dog, sq).save(p)
    print("saved", p.name)
print("done ->", OUT)
