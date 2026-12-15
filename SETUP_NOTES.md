# 《屎淹学校3·非礼勿食》Godot 工程搭建笔记

> 生成日期：2026-09-13。本工程基于 stesproject 的 Godot 2D Top-Down Template 搭建，仅完成文件层面配置，尚未在任何 Godot 编辑器中打开过。

## 1. 模板来源

- 仓库：https://github.com/stesproject/godot-2d-topdown-template
- 版本：**v1.9.4**（浅克隆 commit `ea95789`，`chore(release): bump version to 1.9.4`）
- `.git` 目录已删除，现为普通工程文件。

## 2. Godot 版本要求

- `project.godot` 的 `config/features=PackedStringArray("4.7", "GL Compatibility")`
- README 要求 **Godot 4.4+**（代码用到 typed dictionaries），最新测试版本 4.7.2
- 渲染方式：GL Compatibility（适合低配/移动端），视口 640×360，integer 缩放

✅ **已装 Godot 4.7.2 标准版**（`D:\Godot_v4.7.2-stable_win64.exe`），2026-10-03 已通过无头导入 + 空跑 90 帧验证，无脚本错误。，标准版即可（模板含 C# 文件仅为 DialogueManager 的可选辅助类，主体为 GDScript；若想完全无 C# 警告可装 .NET 版，非必须）。

## 3. 已安装插件（`game/addons/`）

| 插件目录 | 名称 / 版本（plugin.cfg） | 来源 | 版本/commit | 获取方式 |
|---|---|---|---|---|
| `dialogue_manager` | Dialogue Manager **3.10.1** | nathanhoad/godot_dialogue_manager | 随模板内置（无需单独克隆） | 模板自带 |
| `tile_bit_tools` | TileBitTools **1.1.0** | dandeliondino/tile_bit_tools | commit `0bbf10f` | git clone --depth 1 |
| `virtual_joystick` | Virtual Joystick **1.0** | MarcoFazioRandom/Virtual-Joystick-Godot | 分支 `Main`，commit `b90891e` | codeload zip（git clone 两次被网络重置，改用 zip） |

三个插件目录内均已确认存在 `plugin.cfg`。

### 关于 baconandgames 的 SceneManager

- 任务中提到的 `baconandgames/scene-manager` 与 `godot-scene-manager` 仓库均 **404 不存在**。
- baconandgames 名下实际相关仓库是 `Scene-Manager-Plus`，但它是**完整示例工程**（Autoloads + 演示场景），**没有 `addons/` 插件目录**，无可复制的插件。
- 关键：本模板**已经自带**自己的场景切换实现——autoload `SceneManager="*res://scripts/autoloads/SceneManager.gd"`（README 致谢中说明借鉴自 baconandgames 的 godot4-game-template）。**因此无需再装任何 baconandgames 插件，也不要把 Scene-Manager-Plus 的文件复制进来，否则会与模板自带 autoload 冲突。**

## 4. 首次打开工程后的操作清单

1. 安装 Godot 4.4+（建议 4.7.x）编辑器，导入 `game/project.godot`。
2. **Project → Project Settings → Plugins** 中确认/勾选启用：
   - [ ] **Dialogue Manager**（模板 `project.godot` 的 `[editor_plugins]` 已预置启用，正常会自动勾选）
   - [x] **TileBitTools**（已启用）
   - [x] **Virtual Joystick**（已启用）
3. 首次导入会触发全量资源重导入，等待完成；如有报错先检查插件是否全部启用。
4. 模板自带 autoload（`[autoload]` 段）：`Globals`、`SceneManager`、`DataManager`、`Debugger`、`DialogueManager`——均已配好，不要删。

## 5. 对话系统接线（已核对）

- autoload：`DialogueManager` → `res://addons/dialogue_manager/dialogue_manager.gd`，文件夹名与代码引用**一致**。
- 状态机节点：`scripts/state_machine/states/state_dialogue.gd`（`class_name StateDialogue`）通过 `DialogueManager.show_dialogue_balloon(dialogue, title)` 触发对话，并 `await DialogueManager.dialogue_ended`。
- 对话气泡：由 `project.godot` 的 `[dialogue_manager] runtime/balloon_path` 指向 `res://dialogues/balloons/dialogue_balloon.tscn`（文件存在）。
- 示例对话资源：`dialogues/start.dialogue`、`dialogues/commons.dialogue`。

## 6. 开始自己项目时（README 官方说明摘要）

> 可以安全删除所有以 **`playground_`** 开头的场景（位于 `scenes/levels/playground_01/02/03.tscn`），它们仅用于演示。然后在 **`scenes/system/start_screen.tscn`** 场景中配置 **`start_level`** 属性，指定自己的起始关卡。

其他要点：主场景为 `scenes/menus/start_screen.tscn`；`components/` 是可复用组件（血量、背包、交互转移等）；本地化文件在 `local/`；调试器 `Debugger` autoload 可在开发期测试存档/碰撞等。

## 7. 未完成 / 待办

- [ ] 本机安装 Godot 4.4+ 编辑器并首次导入工程（文件层面无法验证编辑器内的导入结果）。
- [x] 手动启用 TileBitTools、Virtual Joystick 两个插件（2026-10-03 已写入 project.godot 并验证）。
- [ ] 删除 `playground_*` 演示场景并设置自己的 `start_level`（建议等首个自有关卡做好后再删）。
- [ ] Virtual Joystick 因网络原因使用 zip 安装，如需后续升级可重新 `git clone` 核对 commit。

---

## 8. 首关「校园总图可行走关卡」（2026-10-03 追加）

### project.godot 改动（改动前已备份为 `project.godot.bak`）

| 键 | 旧值 | 新值 |
|---|---|---|
| `display/window/size/viewport_width` | 640 | **720** |
| `display/window/size/viewport_height` | 360 | **1280** |
| `display/window/stretch/scale_mode` | `"integer"` | **`"fractional"`**（AI 美术非硬像素，integer 会裁切） |
| `application/run/main_scene` | `res://scenes/menus/start_screen.tscn` | **`res://scenes/levels/level_campus.tscn`** |

`window/stretch/mode="canvas_items"` 保持不变。

### 新增文件

- `assets/maps/MAP-00.jpg` —— 复制自 `素材/合格/地图/MAP-00_校园总图.jpg`（原图未动）
- `scenes/levels/level_campus.tscn` / `level_campus.gd` —— 首关场景（固定视角，无相机；碰撞区清单见脚本头注释）
- `entities/player/player_dahuang.gd` —— 主角大黄（ui_* 输入，速度 140，walk/idle 八动画）
- `ui/virtual_joystick_compat.gd` / `virtual_joystick_compat.tscn` —— 虚拟摇杆兼容副本

### ⚠️ Virtual Joystick 插件与 Godot 4.7 不兼容

- Godot 4.7 起引擎自带原生类 `VirtualJoystick`，插件脚本 `addons/virtual_joystick/virtual_joystick.gd` 的 `class_name VirtualJoystick` 直接解析失败（"Class hides a native class"）。
- 按约束未修改 addons/ 内部；改为复制一份到 `ui/virtual_joystick_compat.gd`，仅把类名改为 `VirtualJoystickCompat`，关卡实例化的是 `ui/virtual_joystick_compat.tscn`（贴图仍引用 addons 内资源）。
- 相关：启用全部编辑器插件时 `--headless --import` 会在插件初始化阶段崩溃（signal 11，TileBitTools 初始化失败后崩）。本次导入是临时清空 `[editor_plugins] enabled` 完成的，导完后已恢复原值。**后续若再跑无头导入，需重复此操作**；编辑器内手动导入是否同样崩溃未验证。

### 自测结论（截图 `../screenshot_level.png`）

- 渲染：地图等比铺满 720×1280，狗（约 76px 高）与摇杆 UI 正常显示。
- 移动：强制右移 100 帧 + 下移 100 帧，位移量与速度×时间吻合；方向帧切换正确（右行用 right 帧，停下后为 idle_down）。
- 碰撞：下移被底部围墙（校门右侧段）拦停，未穿墙、未入湖。
- 自测代码保留在 `level_campus.gd`（`self_test` 导出开关），场景中已关闭。

## 9. 编辑器闪退修复（2026-10-04）

- 现象：导入工程后编辑器自动关闭。原因：TileBitTools 在 Godot 4.7 下初始化崩溃 + virtual_joystick 插件脚本 class_name 撞 4.7 原生类。
- 处理：`[editor_plugins] enabled` 只保留 dialogue_manager；virtual_joystick 的 .gd 与 plugin.cfg 移出工程到 `../game_extras/virtual_joystick_scripts/`（贴图保留在 addons 下，兼容副本在用）；删除 `.godot` 缓存重导入；`config/icon` 的失效 UID 改为 `res://icon.png`。
- 验证：导入 + 空跑 90 帧零报错。
- 若以后要用地块编辑，TileBitTools 需找兼容 4.7 的版本再启用。

## 10. 捏人界面按钮被裁修复（2026-10-04）

- 现象：在编辑器内嵌 Game 视图跑捏人界面，底部「开始这一天」按钮够不着。原因：内嵌面板比 1280 矮时是直接裁画面而非缩放，按满高度绝对排布的 UI 底部被裁掉。
- 处理：`char_create.gd` 改为三段式布局——标题固定顶部、表单（名字/性别/选狗）放进 ScrollContainer、「开始这一天」钉在外层底部不随滚动，窗口再矮按钮也永远可见；品种图 200→180 让 720×1280 下无需滚动。
- 验证：`--resolution 720x900` 矮窗口自测截图（`../screenshot_charcreate.png`）按钮可见；720×1280 完整窗口截图（`../screenshot_charcreate_1280.png`）布局正常。自测新增 `self_test_exit_after_shot` 导出开关（只截图不模拟确认），场景中均已关闭。
- 建议：日常跑游戏用 F5 独立窗口，别在内嵌 Game 视图里跑。
