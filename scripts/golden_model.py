#!/usr/bin/env python3
import argparse
from pathlib import Path

try:
    import cv2  # noqa: F401
    import numpy as np
except Exception:  # pragma: no cover
    cv2 = None
    np = None


def saturate(value: int) -> int:
    return max(0, min(255, value))


def filter_stream(pixels: list[int], mode: str) -> list[int]:
    out = []
    prev1 = 0
    prev0 = 0
    for pixel in pixels:
        if mode == "blur":
            value = (prev1 + prev0 + pixel) // 3
        elif mode == "sharpen":
            value = 2 * pixel - prev0
        elif mode == "edge":
            value = abs(pixel - prev0)
        else:
            value = pixel
        out.append(saturate(value))
        prev1, prev0 = prev0, pixel
    return out


def main() -> int:
    parser = argparse.ArgumentParser(description="Generate image accelerator golden vectors")
    parser.add_argument("--width", type=int, default=8)
    parser.add_argument("--height", type=int, default=8)
    parser.add_argument("--mode", choices=["pass", "blur", "sharpen", "edge"], default="blur")
    parser.add_argument("--out", default="out")
    args = parser.parse_args()

    pixels = [(idx * 3) & 0xFF for idx in range(args.width * args.height)]
    expected = filter_stream(pixels, args.mode)

    out_dir = Path(args.out)
    out_dir.mkdir(parents=True, exist_ok=True)
    (out_dir / "input.hex").write_text("\n".join(f"{p:02x}" for p in pixels) + "\n", encoding="utf-8")
    (out_dir / "expected.hex").write_text("\n".join(f"{p:02x}" for p in expected) + "\n", encoding="utf-8")
    print(f"generated pixels={len(pixels)} mode={args.mode} out={out_dir}")
    if cv2 is None:
        print("note: OpenCV not installed; stream model path was used")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())

