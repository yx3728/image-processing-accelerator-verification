#!/usr/bin/env python3
import argparse
from pathlib import Path


def read_hex(path: str) -> list[int]:
    values = []
    for line in Path(path).read_text(encoding="utf-8").splitlines():
        line = line.strip()
        if line:
            values.append(int(line, 16))
    return values


def main() -> int:
    parser = argparse.ArgumentParser(description="Compare RTL pixel output against golden model")
    parser.add_argument("--expected", required=True)
    parser.add_argument("--actual", required=True)
    args = parser.parse_args()

    expected = read_hex(args.expected)
    actual = read_hex(args.actual)
    mismatches = [
        (idx, exp, got)
        for idx, (exp, got) in enumerate(zip(expected, actual))
        if exp != got
    ]
    if len(expected) != len(actual):
        print(f"length mismatch expected={len(expected)} actual={len(actual)}")
        return 1
    for idx, exp, got in mismatches[:20]:
        print(f"mismatch idx={idx} expected=0x{exp:02x} actual=0x{got:02x}")
    print(f"compare_complete pixels={len(expected)} mismatches={len(mismatches)}")
    return 1 if mismatches else 0


if __name__ == "__main__":
    raise SystemExit(main())

