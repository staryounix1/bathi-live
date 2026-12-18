#!/usr/bin/env python3
# -*- coding: utf-8 -*-

"""
兼容所有 create-dmg 版本的 DMG 打包脚本：
- 不使用 --overwrite
- 如果 DMG 已存在，则自动删除
"""

import os
import shutil
import subprocess
import sys
from pathlib import Path

APP_NAME = "zim_flutter_sdk_example"  # TODO: 修改为你的 .app 名称
APP_PATH = Path("build/macos/Build/Products/Release") / f"{APP_NAME}.app"

OUTPUT_DIR = Path("dist")
DMG_NAME = f"{APP_NAME}.dmg"
VOLUME_NAME = f"{APP_NAME} Installer"


def check_create_dmg():
    exe = shutil.which("create-dmg")
    if exe is None:
        print("错误：未找到 create-dmg，请先执行：brew install create-dmg", file=sys.stderr)
        sys.exit(1)
    return exe


def check_app_exists():
    if not APP_PATH.exists():
        print(f"错误：未找到 .app：{APP_PATH}", file=sys.stderr)
        print("请先执行：flutter build macos --release", file=sys.stderr)
        sys.exit(1)


def build_dmg():
    create_dmg = check_create_dmg()
    check_app_exists()

    OUTPUT_DIR.mkdir(parents=True, exist_ok=True)
    dmg_path = OUTPUT_DIR / DMG_NAME

    # 如果之前生成过，则先删除
    if dmg_path.exists():
        print(f"⚠️ 发现已有 DMG，删除旧文件：{dmg_path}")
        dmg_path.unlink()

    cmd = [
        create_dmg,
        "--volname", VOLUME_NAME,
        str(dmg_path),
        str(APP_PATH),
    ]

    print("\nRunning command:")
    print("  " + " ".join(cmd) + "\n")

    try:
        subprocess.run(cmd, check=True)
    except subprocess.CalledProcessError as e:
        print("❌ create-dmg 执行失败", file=sys.stderr)
        sys.exit(e.returncode)

    print(f"\n✅ DMG 生成成功：{dmg_path.resolve()}")


if __name__ == "__main__":
    build_dmg()