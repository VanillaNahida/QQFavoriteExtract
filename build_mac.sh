#!/bin/bash
# macOS 打包脚本：把源码打成 dist/QQ表情包提取工具.app
# 用法：bash build_mac.sh
set -euo pipefail
cd "$(dirname "$0")"

APP_NAME="QQ表情包提取工具"
BUNDLE_ID="com.vanillanahida.qqfavoriteextract"
export UV_CACHE_DIR="$PWD/.uv-cache"
export PYINSTALLER_CONFIG_DIR="$PWD/.build_icon/pyi"

echo "==> 1/3 安装依赖"
uv sync

echo "==> 2/3 生成 .icns 图标"
mkdir -p .build_icon
.venv/bin/python - <<'PY'
import os
from PIL import Image

src = Image.open('img/icon.png').convert('RGBA')
iconset = '.build_icon/icon.iconset'
os.makedirs(iconset, exist_ok=True)
for size in (16, 32, 64, 128, 256, 512):
    src.resize((size, size), Image.LANCZOS).save(f'{iconset}/icon_{size}x{size}.png')
    src.resize((size * 2, size * 2), Image.LANCZOS).save(f'{iconset}/icon_{size}x{size}@2x.png')
PY
iconutil -c icns .build_icon/icon.iconset -o .build_icon/icon.icns

echo "==> 3/3 PyInstaller 打包"
.venv/bin/python -m PyInstaller \
  --noconfirm --clean --windowed \
  --name "$APP_NAME" \
  --osx-bundle-identifier "$BUNDLE_ID" \
  --icon "$PWD/.build_icon/icon.icns" \
  --specpath .build_icon \
  --workpath build \
  --distpath dist \
  --add-data "$PWD/src/assets:src/assets" \
  --add-data "$PWD/src/fonts:src/fonts" \
  --add-data "$PWD/img:img" \
  --add-data "$PWD/LICENSE:LICENSE" \
  --collect-data qfluentwidgets \
  "$PWD/app_main.py"

echo
echo "完成：dist/$APP_NAME.app"
echo "可拖入「应用程序」文件夹，或直接双击运行。"
