#!/usr/bin/env python3
"""Insert a PEP 427 build tag into a wheel filename."""

from __future__ import annotations

import argparse
import shutil
from pathlib import Path

from packaging.utils import parse_wheel_filename


def parse_args() -> argparse.Namespace:
    parser = argparse.ArgumentParser()
    parser.add_argument("wheel", type=Path)
    parser.add_argument("build_tag")
    parser.add_argument("--out-dir", type=Path, default=None)
    return parser.parse_args()


def main() -> None:
    args = parse_args()
    wheel = args.wheel
    build_tag = args.build_tag

    if not wheel.name.endswith(".whl"):
        raise SystemExit(f"not a wheel file: {wheel}")
    if not build_tag[:1].isdigit():
        raise SystemExit("wheel build tag must start with a digit")

    _, _, existing_build, _ = parse_wheel_filename(wheel.name)
    if existing_build:
        raise SystemExit(f"wheel already has a build tag: {wheel.name}")

    stem = wheel.name[:-4]
    parts = stem.split("-")
    if len(parts) != 5:
        raise SystemExit(f"unexpected wheel filename layout: {wheel.name}")

    output_name = "-".join([parts[0], parts[1], build_tag, *parts[2:]]) + ".whl"
    out_dir = args.out_dir or wheel.parent
    out_dir.mkdir(parents=True, exist_ok=True)
    output_path = out_dir / output_name
    shutil.copy2(wheel, output_path)
    print(output_path)


if __name__ == "__main__":
    main()

