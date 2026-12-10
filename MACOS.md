# macOS 版使用说明

本仓库上游只发布 Windows 版（路径写死 `Tencent Files`、注册表读文档目录、`explorer` 打开文件夹、`.ico` 图标）。
本文件记录在 macOS 上的移植改动与使用方法。**只改了平台相关的 6 个文件 + 3 个新增脚本，业务逻辑（扫描打分、APNG→GIF、marketface XOR 解密）完全没动。**

## 一、安装在哪

| 形态 | 位置 | 用途 |
| --- | --- | --- |
| 应用包（推荐日常用） | `/Applications/QQ表情包提取工具.app` | 双击直接开；已装好，无需再编译 |
| 源码 + 虚拟环境 | `~/Desktop/repo/QQFavoriteExtract`（`.venv` 已建好） | 改代码 / 重新打包用 |
| 打包产物 | `~/Desktop/repo/QQFavoriteExtract/dist/QQ表情包提取工具.app` | 重新打包后从这里复制到 `/Applications` |

应用数据（配置、昵称缓存）在 `~/Library/Application Support/QQ表情包批量提取工具数据目录/`。

## 二、使用步骤

1. **打开 QQ 并登录**，进「表情」→「我的收藏」，把收藏列表**翻到底**，让所有表情缩略图完整加载过一次。
   > 程序读的是 QQ 本地缓存，没被加载过（没缓存到本地）的表情提取不到；反过来，已取消收藏但缓存还在的表情可能被一起提取，属正常现象。

2. 打开 `/Applications/QQ表情包提取工具.app`。首次打开会问「是否查看新手教程」，可跳过。

3. **工作台页**：
   - 「QQ 数据目录」会自动定位（应显示 `~/Library/Containers/com.tencent.qq/Data/Library/Application Support/QQ`）；
   - 「账号」下拉里是 `本机账号 53453e8c` 这种形式 —— macOS 的 QQ 账号目录名是 `nt_qq_<哈希>`而不是 QQ 号，所以显示哈希前 8 位（Windows 版显示 QQ 号 + 昵称，这里查不到昵称）；
   - 「分类」下拉选要提取的类别，见下表；
   - 「保存路径」默认是 `~/Pictures`，可改成任意目录。

4. 点 **「扫描表情包并预览」** → 列表出缩略图后，可单击预览、双击看大图、`空格` 开合详情面板。

5. 导出：
   - 勾选部分表情 → **「导出选中」**；
   - 或 **「导出全部」** 整类导出；
   - 完成后右上角通知里有完整路径，可用「打开文件夹」定位。

### 分类含义

| 分类目录 | 内容 |
| --- | --- |
| `personal_emoji` | 个人收藏表情（就是你收藏夹里的那些） |
| `marketface` | 商店表情原图，本地是 XOR 加密的无扩展名文件，程序会内存解密成 GIF 导出 |
| `emoji-recv` | 聊天里收到的表情，数量巨大，加载慢 |
| `BaseEmojiSyastems` | QQ 系统小黄脸（APNG 动图会自动转 GIF 导出） |
| `emoji-related` | 打字时的候选推荐表情 |
| `pic` | 收藏的图片（与聊天图片混在一起，无法区分） |

## 三、macOS 版与 Windows 版的差异

只有「数据目录定位」和几个平台 API 不同：

| 项 | Windows | macOS |
| --- | --- | --- |
| 数据根目录 | `C:\Users\Public\Documents\Tencent\QQ`（读 `UserDataInfo.ini`） | `~/Library/Containers/com.tencent.qq/Data/Library/Application Support/QQ` |
| 账号子目录 | 纯数字 QQ 号 | `nt_qq_<32位哈希>` |
| 账号子目录内部 | `<QQ号>/nt_qq/nt_data/...` | `<nt_qq_哈希>/nt_data/...`（少一层 `nt_qq`） |
| 应用数据 | `%LOCALAPPDATA%\...` | `~/Library/Application Support/...` |
| 打开文件夹 | `explorer` | Finder（`open` / `open -R`） |
| 窗口图标 | `img/icon.ico` | `img/icon.png` |

表情文件的内部结构（`Emoji/<分类>/Ori|Thumb`、`Pic/<yyyy-MM>/Ori`、marketface 的 XOR 头部）**两平台完全一致**，所以扫描、去重打分、动图转码、解密逻辑一行没改。已在本机真实数据上验证：

- 自动定位到 `nt_qq_53453e8ca0316782e79e85acb76e1a89`；
- `personal_emoji` 扫描出 **234** 个表情，全部能被 Pillow 正常解码；
- `marketface` 扫描出 **119** 个可成功解密的 GIF；
- 导出 5 个文件成功（APNG 自动转 GIF 正常）；
- 完整 GUI 流程（启动 → 选分类 → 扫描 → 出预览 100 张缩略图）离屏跑通。

## 四、常见问题

**1. 提示「未找到QQ数据目录」**
手动选择 `~/Library/Containers/com.tencent.qq/Data/Library/Application Support/QQ`。
若这个目录不存在，说明 QQ 数据放在了非沙盒路径，试 `~/Library/Application Support/QQ`（程序也会自动找这个）；再不行确认用的是 NT 架构新版 QQ 并已登录过。

**2. 导出到 `~/Pictures`、`~/Desktop`、`~/Documents` 时弹出「XXX 想访问你的图片/文件夹」**
这是 macOS 的隐私保护（TCC），点「允许」即可。不想被拦就把保存路径改到 `~/Downloads` 以外的自建目录，例如 `~/Pictures/QQ表情`（首次仍会问一次）。

**3. 账号显示「本机账号 xxxxxxxx」而不是昵称**
macOS 的账号目录是哈希，没有 QQ 号可查昵称。Windows 版会调外部接口查昵称，macOS 版跳过联网查询（也更干净）。

**4. 想换成另一个 QQ 账号的表情**
换账号登录 QQ 后，不同账号会有不同的 `nt_qq_<哈希>` 目录，程序会在账号下拉里列出全部本地账号目录，切换即可；但「本机账号」标签看不出是哪个号，建议逐个点开确认。

**5. 软件更新提示**
「关于」页的检查更新走 GitHub Release，但上游只有 Windows 包，**不要点下载安装**；要升级就 `git pull` 上游代码 → 重新打补丁/合并改动 → `bash build_mac.sh` 重新打包。

## 五、源码运行与重新打包

```bash
cd ~/Desktop/repo/QQFavoriteExtract

# 源码方式运行（首次会自动装依赖）
./run_mac.sh

# 重新打包 .app（产物在 dist/，再复制到 /Applications）
bash build_mac.sh
ditto "dist/QQ表情包提取工具.app" "/Applications/QQ表情包提取工具.app"
```

打包用 PyInstaller（`build_mac.sh`），`--add-data` 带上 `src/assets`、`src/fonts`、`img`、`LICENSE`；
打包 script 是仓库根目录的 `app_main.py`（上游 `src/main.py` 以脚本方式运行时 `from src...` 导入会失败）。

## 六、改动清单

| 文件 | 改动 |
| --- | --- |
| `src/core/config.py` | 新增 macOS 数据目录探测 `detect_macos_qq_data_path()`；账号子目录匹配 `nt_qq_*`；新增 `get_user_data_root()` 兼容两平台目录层级 |
| `src/utils/helpers.py` | `get_app_data_dir()` 支持 macOS；`to_display_path()` 非 Windows 保留 `/` 并缩写 `~`；新增 `open_in_file_manager()` / `reveal_in_file_manager()` |
| `src/core/user_service.py` | 非数字账号（`nt_qq_<哈希>`）显示短标签、不发起昵称查询 |
| `src/views/workspace_view.py` | 打开/定位文件夹改用跨平台 helper；选择目录对话框提示文案改为中性描述 |
| `src/views/setting_view.py` | 「打开缓存目录」改用跨平台 helper |
| `src/app/main_window.py` | macOS 优先用 `img/icon.png` 作为窗口图标 |
| `src/core/app_settings.py` | 修上游首启 bug：`qconfig.set` 默认 `save=True`，主题初始化已把空 `savePath` 写入配置，导致「键不存在」判断失效 → 首次启动保存路径为空、无法导出。改为判空值 |
| `app_main.py` | 新增：PyInstaller 打包入口 |
| `build_mac.sh` | 新增：一键生成 `.app`（生成 `.icns` 图标 + PyInstaller） |
| `run_mac.sh` | 新增：源码方式一键运行 |

> 这些改动**尚未 commit**（遵守「不改上游仓库历史」），完整 diff 存在 `macos-port.patch`，便于上游更新后重新套用或回滚。
