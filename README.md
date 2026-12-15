# 屎淹学校3：非礼勿食 · Godot 版

2D 俯视剧情 RPG（Godot 4.4+），《屎淹学校3》主线游戏的客户端工程：角色创建、剧情对话、地图探索、战斗与存档。

## 特性

- **角色创建流程**作为主入口场景，开局即进捏人/选角。
- **剧情对话系统**：基于 DialogueManager 插件（`addons/`），剧情以 `.dialogue` 声明式文件驱动（`dialogues/`），内容与代码分离。
- **实体与战斗组件**：玩家 / NPC / 敌人（`entities/`），`hit_box` / `hurt_box` 碰撞组件解耦伤害判定。
- **状态机架构**（`scripts/state_machine/`）：角色行为以状态机组织，便于扩展与调试。
- **自动加载全局系统**：`Globals` / `SceneManager` / `DataManager` / `GameState` 统一管理全局状态、场景切换与数据。
- **存档系统**：`SaveFileManager.gd` + 用户偏好，支持多存档槽位。
- **多语言**：`local/translations.csv` 驱动（含英 / 意翻译）。
- **表现层**：自定义着色器（`shaders/`）、粒子特效（`particles/`）、TileMap 导航（`tilemap_navigation.gd`）。
- 146 个 GDScript 脚本、65 个场景文件；GDScript 全程使用类型标注。
- 工程基于 MIT 开源模板 [godot-2d-topdown-template](https://github.com/stesproject/godot-2d-topdown-template) 深度扩展，原 LICENSE 保留在仓库内。

## 运行方式

1. 安装 Godot 4.4 或更高版本（开发验证用的是 4.7.2）。
2. 用 Godot 项目管理器导入本目录（`project.godot`）。
3. F5 运行，主场景为角色创建界面。

## 目录结构

```
scripts/        全局脚本、自动加载单例、状态机、存档、设置菜单、导航
entities/       玩家 / NPC / 敌人实体与战斗碰撞组件
scenes/         关卡、HUD、菜单、系统场景
components/     可复用 UI/交互组件
items/          物品定义
dialogues/      剧情对话文件（DialogueManager 格式）
assets/         角色/场景美术资源
tilesets/       地图瓦片集
shaders/        自定义着色器
particles/      粒子特效
local/          多语言翻译表
addons/         DialogueManager 等第三方插件
```

## 截图

| 角色创建 | 游戏画面 |
|---|---|
| ![角色创建](docs/screenshots/screenshot_charcreate.png) | ![游戏画面](docs/screenshots/screenshot_level.png) |

| 灰盒测试 |
|---|
| ![灰盒测试](docs/screenshots/screenshot_graybox.png) |

## 说明

- 剧情世界观、联机玩法见姊妹仓库：网页联机版（TypeScript + React + WebSocket 权威服务器）。
- 部分美术素材为 AI 生成素材包，完整剧情文档与素材清单不在本仓库内。
