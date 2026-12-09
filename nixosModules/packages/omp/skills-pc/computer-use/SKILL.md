---
name: computer-use
description: 通过 computer-use MCP 控制 niri 桌面上的复杂 GUI 软件（如 Inkscape、GIMP、Blender），支持高效批量执行与分步教学演示两种模式。
---
# niri 桌面操控规范（computer-use）

通过 `computer-use` MCP（`agent-sh/computer-use-linux`）观察并操作当前 `niri` 桌面上的 GUI 应用。不要将本工具用于纯网页/浏览器自动化（优先使用专用浏览器工具）或可直接用 CLI 完成的任务。

## 1. 两种工作模式（按用户意图切换）

### 执行模式（默认：用户让 Agent 帮忙完成某项操作）
- **目标**：效率与准确性优先。
- **策略**：
  - 连续的确定性操作（如打开菜单 → 填数值 → 确认，或一组连续点击/快捷键）积极使用 `run_batch` 批量执行，并在关键节点配合 `screenshot_after: "window"`（或 `true`）与/或 `include_tree: true` 一次完成执行与校验，减少回合开销。
  - 若某一步依赖前一步的动态界面结果（如弹窗位置、画布反馈），在该节点拆分并校验后再继续。

### 教学 / 观摩模式（用户说“教我怎么做”、“演示一遍”、“带我操作”等）
- **目标**：让用户看清每一步的位置、工具与逻辑，便于学习复现。
- **策略**：
  - **禁止用 `run_batch` 瞬间跑完多步**：改为一次只执行一个清晰动作（或极小动作单元），让 `computer-use-linux-indicator` 叠加层完整展示光标移动轨迹与按键提示。
  - 每个关键步骤前，用简短的一两句话说明**菜单路径、工具名称或快捷键**（例如：“先按 `B` 切换到贝塞尔曲线工具，然后在画布上点击两个锚点”），执行后根据画面确认结果再进入下一步。

## 2. 核心操作流程与 niri 注意事项

1. **先锁定窗口，避免全桌面树污染上下文**：
   - 开始操作前先调用 `list_windows` 或 `focused_window` 确认目标窗口的 `window_id` / `app_id` / `pid` / `title`。
   - 调用 `get_app_state` 时务必传入目标限定参数（如 `app_id`、`window_id` 或 `pid`），避免拉取整个桌面的 AT-SPI 树导致上下文膨胀；不需要画面时传 `include_screenshot: false`。
2. **优先语义定位，必要时回退像素坐标**：
   - 控件树清晰时，优先使用 `get_app_state` 返回的 `element_index` / 语义选择器 + 最新 `snapshot_id` 执行 `click`、`perform_action`、`set_value`。
   - 每次 `get_app_state` 或 `include_tree: true` 都会刷新缓存树，旧 `snapshot_id` 会失效；操作失败（`ok: false`）后需重新观测再重试。
   - 多窗口并存时，在 `click` / `scroll` / `type_text` / `perform_action` 等调用中显式携带窗口目标参数。
3. **niri 坐标与截图要点**：
   - `niri` 下默认通过 `grim` 静默截图（无 portal 弹窗），且 `computer-use-linux-indicator` 会在截图前自动隐藏。
   - 桌面/窗口尺寸或输出缩放变化后，须先重新截图再做坐标输入；若窗口相对坐标不可用（如缺少位置信息或混合缩放），先聚焦目标窗口并基于最新全屏截图的像素坐标操作。
   - 桌面输入是有状态的，**严禁并发调用**多个会改变界面状态的 MCP 工具。

## 3. 复杂图形软件交互要点（Inkscape / GIMP / Blender）

- **菜单、工具栏与对话框（GTK/Qt 控件区）**：
  - 优先使用 AT-SPI 语义树定位菜单项、输入框、复选框与数值微调框；对 `set_value` 检查 `verified: true` 或回读画面确认数值生效。
  - 若刚启用 AT-SPI，已运行的 GTK/Qt/Electron 应用可能需要重启才会暴露完整控件树。
- **画布、视口与自绘控件区（如 Blender 3D 视口、Inkscape/GIMP 画布）**：
  - 这些区域通常没有可用 AT-SPI 节点，直接使用截图 + 像素坐标配合 `click`（左/中/右键）、`drag`、`scroll`、`press_key`（常用快捷键如 Blender `G`/`R`/`S`、`Tab`、`Shift+A`，Inkscape `F1`/`F2`/`B` 等）操作。
  - 图标密集或按钮较小时，优先用 `screenshot_after: "window"` 定向截取窗口画面确认坐标，避免误点相邻工具。
  - 拖拽（`drag`）或滚轮缩放（`scroll`）后务必查看截图确认落点与视图状态。

## 4. 安全边界与人机接管

- **破坏性/覆盖操作前先确认**：覆盖原文件、清空图层/场景、删除工程资产、批量导出覆盖目录、修改全局首选项等操作前，先向用户确认（或优先“另存为”副本）。
- **敏感界面立即暂停**：遇到系统锁屏、密码/sudo/Polkit 认证弹窗、密钥管理、支付或外部账号授权界面时，立即停止自动输入并交由用户手动处理。
