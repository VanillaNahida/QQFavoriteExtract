"""macOS 打包入口（PyInstaller 从仓库根目录分析依赖时使用）。

直接 `python -m src.main` 仍是日常开发运行方式；此文件只给打包用。
"""

from src.main import main

if __name__ == '__main__':
    main()
