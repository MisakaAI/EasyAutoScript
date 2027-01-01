#!/usr/bin/env python3
"""以普通用户身份安装最新版 Nextcloud x86_64 AppImage，需要 Pillow。"""

import hashlib
import json
import os
import shutil
import subprocess
import sys
import tempfile
import urllib.request
from itertools import chain
from pathlib import Path

from PIL import Image

API_URL = "https://api.github.com/repos/nextcloud-releases/desktop/releases/latest"
HOME = Path.home()
APP_DIR = HOME / "Applications"
APPIMAGE = APP_DIR / "Nextcloud.AppImage"
ICON_BASE = HOME / ".local/share/icons/hicolor"
ICON_NAME = "nextcloud-appimage"
ICON_SIZES = (16, 22, 24, 32, 48, 64, 128, 192, 256)
DESKTOP_DIR = HOME / ".local/share/applications"
DESKTOP_FILE = DESKTOP_DIR / "nextcloud-appimage.desktop"


def download_appimage(target: Path) -> str:
    print("正在获取 Nextcloud 最新版本……")
    with urllib.request.urlopen(API_URL, timeout=30) as response:
        release = json.load(response)

    version = release["tag_name"].removeprefix("v")
    asset = next(
        (
            item
            for item in release["assets"]
            if item["name"].endswith("-x86_64.AppImage")
        ),
        None,
    )
    if asset is None:
        raise RuntimeError("没有找到 x86_64 AppImage")

    print(f"正在下载：{asset['name']}")
    sha256 = hashlib.sha256()
    with urllib.request.urlopen(asset["browser_download_url"], timeout=60) as response:
        with target.open("wb") as file:
            while chunk := response.read(1024 * 1024):
                file.write(chunk)
                sha256.update(chunk)

    if target.stat().st_size != asset["size"]:
        raise RuntimeError("AppImage 下载不完整，文件大小不符")
    digest = asset.get("digest") or ""
    if digest.startswith("sha256:") and digest != f"sha256:{sha256.hexdigest()}":
        raise RuntimeError("AppImage SHA-256 校验失败")
    return version


def extract_appimage_icon(appimage: Path) -> Image.Image:
    print("正在提取 Nextcloud 图标……")
    result = subprocess.run(
        [appimage, "--appimage-extract"],
        cwd=appimage.parent,
        stdout=subprocess.DEVNULL,
        stderr=subprocess.PIPE,
        text=True,
        timeout=120,
    )
    if result.returncode:
        raise RuntimeError(
            f"AppImage 解包失败（{result.returncode}）：{result.stderr.strip()}"
        )

    root = appimage.parent / "squashfs-root"
    # 优先使用高清 PNG；.DirIcon 也可能指向 Pillow 无法读取的 SVG。
    candidates = [
        root / "usr/share/icons/hicolor/512x512/apps/Nextcloud.png",
        root / "Nextcloud.png",
        root / ".DirIcon",
        root / "usr/share/pixmaps/Nextcloud.png",
    ]
    icon_names = {"nextcloud", "com.nextcloud.desktopclient.nextcloud"}
    fallback = (
        path
        for path in root.rglob("*")
        if path.suffix.lower() in {".png", ".ico", ".jpg", ".jpeg", ".webp"}
        and path.stem.casefold() in icon_names
    )
    icon = None
    for path in chain(candidates, fallback):
        if not path.is_file():
            continue
        try:
            with Image.open(path) as image:
                if icon is None or image.width > icon.width:
                    icon = image.convert("RGBA")
        except OSError:
            continue
        if icon.width >= 512:
            break
    if icon is None:
        raise RuntimeError("AppImage 中没有可用的 Nextcloud 图标")
    return icon


def install_appimage() -> tuple[str, Image.Image]:
    APP_DIR.mkdir(parents=True, exist_ok=True)
    # 在安装目录内暂存，下载、校验和图标提取成功后再原子替换旧版。
    with tempfile.TemporaryDirectory(dir=APP_DIR) as temp_dir:
        target = Path(temp_dir) / APPIMAGE.name
        version = download_appimage(target)
        target.chmod(0o755)
        icon = extract_appimage_icon(target)
        target.replace(APPIMAGE)
    return version, icon


def install_icons(icon: Image.Image) -> None:
    print(f"正在安装多尺寸 PNG 图标，源图：{icon.width}×{icon.height}")
    for size in ICON_SIZES:
        directory = ICON_BASE / f"{size}x{size}" / "apps"
        directory.mkdir(parents=True, exist_ok=True)
        resized = icon.resize((size, size), Image.Resampling.LANCZOS)
        resized.save(directory / f"{ICON_NAME}.png", optimize=True)

    # 避免 Cinnamon/GTK 优先使用旧版有问题的 SVG。
    old_svg = ICON_BASE / "scalable/apps" / f"{ICON_NAME}.svg"
    old_svg.unlink(missing_ok=True)


def escape_desktop_string(value: str) -> str:
    return (
        value.replace("\\", "\\\\")
        .replace("\n", "\\n")
        .replace("\r", "\\r")
        .replace("\t", "\\t")
    )


def quote_desktop_exec_arg(value: str) -> str:
    # Exec 参数和 Desktop Entry 字符串各有一层转义，% 还会被解析为字段代码。
    for char in ("\\", '"', "`", "$"):
        value = value.replace(char, "\\" + char)
    return '"' + escape_desktop_string(value.replace("%", "%%")) + '"'


def create_desktop_file(version: str) -> None:
    DESKTOP_DIR.mkdir(parents=True, exist_ok=True)
    version = escape_desktop_string(version)
    content = f"""[Desktop Entry]
Version=1.0
Type=Application
Name=Nextcloud
Name[zh_CN]=Nextcloud
GenericName=Desktop Sync Client
GenericName[zh_CN]=桌面同步客户端
Comment=Nextcloud desktop client {version}
Comment[zh_CN]=Nextcloud 桌面客户端 {version}
Exec={quote_desktop_exec_arg(str(APPIMAGE))}
TryExec={escape_desktop_string(str(APPIMAGE))}
Icon={ICON_NAME}
Terminal=false
Categories=Network;FileTransfer;
StartupNotify=true
PrefersNonDefaultGPU=false
X-AppImage-Version={version}
"""
    DESKTOP_FILE.write_text(content, encoding="utf-8")
    DESKTOP_FILE.chmod(0o644)
    validator = shutil.which("desktop-file-validate")
    if validator:
        subprocess.run([validator, DESKTOP_FILE], check=True)


def refresh_desktop_environment() -> None:
    os.utime(ICON_BASE, None)
    # Linux Mint 用户级 hicolor 缓存有时会生成失败，不影响直接查找 PNG。
    gtk_cache = shutil.which("gtk-update-icon-cache")
    if gtk_cache:
        result = subprocess.run([gtk_cache, "-f", "-t", ICON_BASE])
        if result.returncode:
            print("警告：GTK 图标缓存刷新失败。", file=sys.stderr)
            try:
                (ICON_BASE / ".icon-theme.cache").unlink(missing_ok=True)
            except OSError as exc:
                print(f"警告：无法清理临时缓存：{exc}", file=sys.stderr)

    updater = shutil.which("update-desktop-database")
    if updater and subprocess.run([updater, DESKTOP_DIR]).returncode:
        print("警告：桌面数据库刷新失败。", file=sys.stderr)


def main() -> None:
    try:
        version, icon = install_appimage()
        install_icons(icon)
        create_desktop_file(version)
        refresh_desktop_environment()
    except KeyboardInterrupt:
        sys.exit(130)
    except Exception as exc:
        sys.exit(f"安装失败：{exc}")

    print(f"\nNextcloud {version} 安装完成")
    print(f"程序：{APPIMAGE}")
    print(f"桌面：{DESKTOP_FILE}")
    print("启动：gtk-launch nextcloud-appimage")


if __name__ == "__main__":
    main()
