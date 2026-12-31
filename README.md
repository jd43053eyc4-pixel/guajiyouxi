# 挂机修仙 · 0.3.0 问道塔收徒

一款水墨像素风的 2D 修仙放置游戏。点击吐纳，从凡人一路修炼至飞升；在问道塔救下遇险的修士，查看根骨和专长，再决定是否收徒。

**[下载 Windows 64 位便携版](https://github.com/jd43053eyc4-pixel/guajiyouxi/releases/download/v0.3.0/guajiyouxi-v0.3.0-Windows-x64.zip)** · [游玩说明](docs/游玩说明.txt) · [开发日志](docs/开发日志.md)

完整解压 ZIP，双击 `挂机修仙.exe`。请把同名 `.pck` 文件留在旁边，无需安装 Godot。旧版玩家先退出游戏再打开新版，原有进度会自动继承。

![修炼与门下弟子](docs/screenshots/training.png)

## 开始修炼

- 点击人物或按空格获得修为和灵石。炼气三层开启自动修炼，小境界自动提升，大境界手动突破。
- 在洞府建造聚灵阵和灵石矿，升级功法、法宝和灵宠。离线收益最多累计 12 小时。
- 打开「秘境」登上问道塔。已登过塔的角色也可以直接点「入塔历练」，救人后选择收徒、送下山或稍后再看。

## 门下弟子

最多收 6 人。弟子按专长自动上任，每 30 秒结算一轮，离线也能完成差事。可在「弟子」中改派，或打开「门中纪事」查看回报。

| 管理洞府 | 改良法宝 | 参悟功法 |
| --- | --- | --- |
| 提升建筑效果，定期收取灵石 | 为青霄剑刻下永久铭纹，每重增加 2% 法宝倍率 | 按当前修炼速度带回修为 |

| 救人后查看根骨 | 弟子名册与差事 |
| --- | --- |
| ![根骨与专长](docs/screenshots/rescue.png) | ![派任差事](docs/screenshots/disciples.png) |

## 从源码运行

使用 Godot 4.5.1 Standard 导入 `project.godot`，按 F5 运行。

- `src/path.gd`：境界换算、资源与建筑、分配、奇遇、存档和统一半秒结算。
- `src/school.gd`：问道塔求救、根骨与专长、收徒、差事、铭纹与出师。`src/hall.gd`：救人对话、弟子名册和门中纪事。
- `src/ink.gd`、`src/pages.gd`：绘制、排版、热区和各功能页。界面优先使用 Windows 自带楷体和微软雅黑。
- `src/main.gd`：输入、音效、窗口、自动保存和恢复进度。
- `art/`：可直接使用的素材。`dev/paint.py`、`dev/sprite.py` 和 `dev/pupils.py` 可用 Python、Pillow 和 NumPy 重新绘制。游戏运行不依赖 Python。

在项目目录中运行以下 PowerShell 命令，`godot` 代表 Godot 4.5.1 的命令行程序：

```powershell
New-Item -ItemType Directory -Force .tools, dist
New-Item -ItemType File -Force .tools/.gdignore, dist/.gdignore
godot --headless --import
godot --headless --script res://dev/check.gd
godot --script res://dev/preview.gd -- --preview
godot --headless --export-pack 'Windows Desktop' 'dist/挂机修仙.pck'
```

开发检查写入 `.tools/`，预览使用模拟数据，不读写玩家进度。
模拟从炼气三层、80 灵石起步，每种建筑各建一座，默认自动分配，每分钟检查一次突破，不领奇遇。
0.3.0 版在该策略下不收徒首次飞升约 6.32 天。种子 417 下每分钟处理登塔求救，收满 6 人、保留默认差事，约 3.54 天。实际时长取决于布局、根骨、差事、丹药、奇遇和玩家操作。
点击顶部灵石明细查看五类持续收入。弟子理事按 30 秒单列，点击、突破、登塔及奇遇另行结算。

玩家存档位于 `%APPDATA%\Godot\app_userdata\挂机修仙\journey.json`。在线和离线都调用 `advance()`，每整秒推进弟子差事，离线至多结算 12 小时。
0.3.0 在存档增加可选 `school` 字段，不改变 `balance_version=2`。旧档沿用现有进度，已登塔即可重返旧层历练。模拟存档写入 `.tools/test.json`。

便携版将原版 Godot Windows 可执行程序与同名 PCK 放在一起，授权文本在 `dist/Godot-LICENSE.txt`。
若要导出更小的正式发行版，可在 Godot 安装同版本 Standard 导出模板后，使用 Windows Desktop 预设导出到新目录。
