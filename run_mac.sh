#!/bin/bash
# 源码方式直接运行（不打包）。首次执行会自动安装依赖。
# 用法：bash run_mac.sh   或   ./run_mac.sh
set -euo pipefail
cd "$(dirname "$0")"

export UV_CACHE_DIR="$PWD/.uv-cache"

if [ ! -x .venv/bin/python ]; then
  echo "==> 首次运行，正在安装依赖…"
  uv sync --no-dev
fi

exec .venv/bin/python -m src.main
