#!/usr/bin/env python3
"""水培种子盆一次性转换：1536×1536 原始 PNG → 1200×2000 WebP q95（legacy 口径）。

## 为什么单独一个脚本

`tools/normalize_plant_art.py` 的 SKIP 清单含 `assets/plants/shared/`（土培
`shared_seed.webp` 是 1200×2000 legacy 定稿，重排会破坏一致性）；
`tools/convert_assets_webp.py` 只做**等尺寸转码**、不 resize。水培种子图是
1536 画布、盆宽 529 / 盆底 y≈1361，需要按 legacy 口径（盆宽 795、盆心
x≈600、盆底 y≈1998）等比放大重排，故另开一次性脚本，**不改既有脚本语义**。

## 口径（实测 2026-11-30）

- 源：3 张 1536×1536 PNG，alpha>30 口径盆 bbox 宽 529、盆轴 x=769、盆底 y=1361；
- 目标：1200×2000 画布，盆宽 795（缩放 s = 795/529），盆心 x=600、盆底 y=1998；
- 编码：RGBA / WebP quality=95 method=6（与 `convert_assets_webp.py` 同档，alpha 无损）。

## 备份 / 幂等

源 PNG 从 `assets/_originals/png_webp_batch_2026_11/plants/shared/`（不进包）读回，
转换成功后删除实际资源目录里的 PNG（备份保留）。已产出 WebP 且 PNG 已移走 → 跳过。

用法：`python3 tools/convert_hydro_seed.py`
"""
from __future__ import annotations

from pathlib import Path

import numpy as np
from PIL import Image

ROOT = Path(__file__).resolve().parents[1]
LIVE = ROOT / "assets" / "plants" / "shared"
BACKUP = ROOT / "assets" / "_originals" / "png_webp_batch_2026_11" / "plants" / "shared"

NAMES: tuple[str, ...] = (
    "hydro_seed.png",
    "hydro_seed_wilting.png",
    "hydro_seed_dead.png",
)

# 源图（1536×1536）与 legacy 目标画布（1200×2000）的盆锚点。
CANVAS_W, CANVAS_H = 1200, 2000
SOURCE_POT_WIDTH = 529.0
SOURCE_POT_CENTER_X = 769.0
SOURCE_POT_BOTTOM_Y = 1361.0
TARGET_POT_WIDTH = 795.0
TARGET_POT_CENTER_X = 600.0
TARGET_POT_BOTTOM_Y = 1998.0
SCALE = TARGET_POT_WIDTH / SOURCE_POT_WIDTH


def source_of(name: str) -> Path:
    """优先读备份原图（可重复执行），否则读实际资源目录。"""
    backed_up = BACKUP / name
    return backed_up if backed_up.exists() else LIVE / name


def convert(name: str) -> tuple[int, int, int, bool]:
    """转换单张，返回 (源字节, WebP 字节, 源宽, 尺寸与 alpha 是否通过校验)。"""
    src = source_of(name)
    dst = LIVE / (Path(name).stem + ".webp")
    if not src.exists():
        if dst.exists():
            return 0, dst.stat().st_size, 0, True
        raise FileNotFoundError(f"找不到源图：{src}")

    png_bytes = src.stat().st_size
    with Image.open(src) as raw:
        im = raw.convert("RGBA")
    if im.size != (1536, 1536):
        raise ValueError(f"{name} 源画布应为 1536×1536，实际 {im.size}")

    new_w = round(im.width * SCALE)
    new_h = round(im.height * SCALE)
    resized = im.resize((new_w, new_h), Image.LANCZOS)

    canvas = Image.new("RGBA", (CANVAS_W, CANVAS_H), (0, 0, 0, 0))
    paste_x = round(TARGET_POT_CENTER_X - SOURCE_POT_CENTER_X * SCALE)
    paste_y = round(TARGET_POT_BOTTOM_Y - SOURCE_POT_BOTTOM_Y * SCALE)
    canvas.alpha_composite(resized, (paste_x, paste_y))

    dst.parent.mkdir(parents=True, exist_ok=True)
    canvas.save(dst, "WEBP", quality=95, method=6)

    with Image.open(dst) as back:
        out = back.convert("RGBA")
    size_ok = out.size == (CANVAS_W, CANVAS_H)
    alpha_ok = bool(
        np.array_equal(
            np.asarray(canvas)[:, :, 3],
            np.asarray(out)[:, :, 3],
        )
    )
    # 盆底锚点自检：底部 4px 内、x≈600 附近应存在不透明基座行程。
    a = np.asarray(out)[:, :, 3] > 60
    base_ok = any(
        bool(a[y, int(TARGET_POT_CENTER_X)]) for y in range(CANVAS_H - 4, CANVAS_H)
    )
    if not (size_ok and alpha_ok and base_ok):
        raise ValueError(
            f"{name} 校验失败：size={size_ok} alpha={alpha_ok} 盆底={base_ok}"
        )

    # 原 PNG 已备份；实际资源目录只留 WebP，避免打进包。
    # 仅在备份确实存在时才删源，保证没有备份的机器不会丢素材。
    live_png = LIVE / name
    if live_png.exists() and (BACKUP / name).exists():
        live_png.unlink()

    return png_bytes, dst.stat().st_size, im.width, True


def main() -> None:
    total_before = 0
    total_after = 0
    for name in NAMES:
        before, after, src_w, ok = convert(name)
        total_before += before
        total_after += after
        print(
            f"{name:24s} {src_w}×{src_w if src_w else 0} → {CANVAS_W}×{CANVAS_H} "
            f"{before / 1024:7.0f}K → {after / 1024:6.0f}K  "
            f"({after / before * 100 if before else 0:4.1f}%)  ok={ok}"
        )
    print(
        f"合计 {total_before / 1048576:.2f}M → {total_after / 1048576:.2f}M；"
        f"原 PNG 备份于 {BACKUP.relative_to(ROOT)}（不进包）"
    )


if __name__ == "__main__":
    main()
