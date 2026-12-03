---
name: rust
description: Rust 工程编写规范与习惯：模块导入与可见性原则、Clean Cutover 与验证红线、文档注释、项目分层架构、错误处理与交叉编译约定
---
# Rust 编写规范与工程习惯

## 1. 模块导入与可见性四原则

1. **跨模块自由函数与常量不直接 `use`**：
   - 调用外部模块的自由函数或常量时，保留父模块前缀（如 `config::load_config(...)`、`fs::read_to_string(...)`），提升调用点可读性与来源透明度。
   - 例外：`#[cfg(test)] mod tests { use super::*; }` 允许通配导入。
2. **低频类型不顶置 `use`**：
   - 当前文件仅出现 1–2 次的类型不单独在顶部 `use`，直接使用限定路径或 `模块::类型`（如 `std::path::PathBuf`、`http::StatusCode`）。
   - 仅当类型在当前文件出现 `>= 3` 次时，才在顶部 `use`。
3. **仅用于方法解析的 Trait 匿名导入**：
   - 仅为调用关联方法而引入 Trait 时，优先使用 `use path::Trait as _;`（如 `use anyhow::Context as _;`、`use std::io::Write as _;`），避免污染命名空间。
4. **最小可见性**：
   - 默认私有；仅同父模块可见用 `pub(super)`；仅 crate 内共享用 `pub(crate)`；仅对外暴露的顶层 API 才使用 `pub`。

## 2. Clean Cutover 与验证红线

- **彻底切换**：重构或替换实现时，同步迁移所有调用方并删除旧实现、兼容垫片（shim）、别名、死代码、未使用参数与 `TODO` 占位。
- **零警告验证**：每次代码改动必须通过以下检查：
  ```bash
  cargo fmt --check
  cargo check --all-targets
  cargo test
  ```
  要求 `cargo check --all-targets` 保持 **0 警告**，不允许用 `#[allow(dead_code)]` 掩盖未清理的废弃代码。

## 3. 架构与工程习惯

- **入口与模块分层**：
  - `main.rs` 保持轻量（CLI 解析、日志/运行时初始化、调度分发），核心业务逻辑下沉至 `lib.rs` 及私有子模块。
  - HTTP 服务与客户端统一归口 `http/` 模块，集中管理路由、Handler、DTO 与客户端调用，避免散落各处。
- **单一二进制多模式服务**：
  - 多服务/多角色场景优先使用单一二进制 + `clap` 子命令统一入口，共用 `-c` / `--config` 参数（默认 `config.yaml`）。
- **强类型契约与高危操作**：
  - `serde` 结构体严格对齐接口契约，不滥用 `#[serde(default)]` 掩盖缺失字段。
  - 删除、覆盖、重置等高危操作必须显式传参确认，不做静默兜底。
- **错误处理**：
  - 应用层使用 `anyhow::Result` 配合 `.context(...)` 附加上下文。
  - 库代码或需要映射 HTTP 状态码/业务错误码的边界层，使用自定义错误枚举（如 `thiserror`）。
  - 网络、文件 I/O 及外部输入路径严禁裸 `.unwrap()` / `.expect()`。
- **Windows 轻量工具交叉编译**：
  - 优先采用 `i686-pc-windows-gnu` 目标，Release 配置开启 `panic = "abort"` 减小体积；在 Nix 环境中配合 `cross.makeRustPlatform` 构建。
- **函数文档注释**：
  - 每个函数都需要编写文档，在函数签名附近使用 Markdown 格式的 Rustdoc 注释（`///`，模块顶部概览使用 `//!`），简明说明函数职责、关键参数/返回值及边界或错误行为。
