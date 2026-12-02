---
name: nix
description: Nix / NixOS 编写规范与习惯：构建红线、仓内模块封装、SOPS 密钥边界、打包与 impermanence 约定及求值验证流程
---
# Nix / NixOS 编写规范与工程习惯

## 1. 硬性红线

1. **普通用户与默认 Store**：
   - 常规 `nix eval` / `nix build` / `nix flake check` 一律使用普通用户与默认 `/nix/store`，禁止加 `sudo` 或 `--store`（仅明确操作 HPC 特定用户 store 时例外）。
2. **禁止绕过仓内封装**：
   - 修改配置前先检索仓内已有模块，尽量使用 `nixos.services.*` 与 `nixos.system.sops.secrets` 等封装，除非不要，否则不要写裸 `services.nginx.virtualHosts`、`services.postgresql.ensureUsers` 或裸 `sops.secrets`。
3. **SOPS 密钥安全边界**：
   - 严禁代写明文密钥到 SOPS 文件；仅在 Nix 模块中声明所需 key 路径并告知用户补充（注意：求值阶段会校验 key 是否存在于对应设备的 SOPS YAML 中）。
4. **模块改动边界**：
   - 常规业务配置或单主机调整不得擅自改动 `nixosModules/` 通用模块；确需调整通用模块时应明确评估对全仓所有主机的影响。

## 2. 模块与代码风格

- **自动发现**：
  - 目录模块使用 `imports = lib.findModules ./.;` 自动发现子模块。
- **可选服务模块约定**：
  - 默认禁用：使用 `lib.types.nullOr (lib.types.submodule { ... })` + `default = null`，配置体用 `lib.mkIf (cfg != null)` 包裹，确保未启用主机零开销、零副作用。
  - 网络与安全：服务默认仅监听 `127.0.0.1`，对外统一经由 `nixos.services.nginx.https` 反代，并为 `systemd.services` 配置必要的沙箱加固选项。
- **语法与格式**：
  - 善用 Nix 管道符 `|>` 保持数据流清晰；修改后统一使用 `nixfmt` 格式化。
  - **克制使用 `let ... in`（禁止滥用）**：不要把一次性、简短或非核心的局部表达式强行抽成 `let` 绑定；仅在以下场景使用 `let ... in`：
    1. 逻辑重点或高频复用（重复很多次）的表达式/辅助函数；
    2. 将来可能频繁变动、适合置顶集中强调的配置项（例如：某个服务需要对若干用户分别启用且该用户列表未来会经常增删，可用 `let` 在文件最前面突出列出）。

## 3. 打包与持久化习惯

- **仓内包组织**：
  - 新增包放入 `overlay/packages/`：Python 库进入 `pythonOverlay`，CLI 与常规包通过 `pkgs.callPackage` 引入。
  - 上游补丁优先在本仓通过 `overrideAttrs` 或 flake inputs 处理，不污染 `nixpkgs` fork。
- **常见构建器**：
  - Rust 项目使用 `rustPlatform.buildRustPackage`；前端项目使用 `buildNpmPackage` 配合 `prefetch-npm-deps` 生成 `npmDepsHash`。
- **无状态系统持久化**：
  - 配合 `impermanence`，有状态服务与需要保留的数据目录必须显式声明到 `/nix/persistent`（或 `/nix/nodatacow` 用于数据库/虚拟机镜像）。

## 4. 验证与联调流程

- 新建文件须先 `git add -N <file>`（intent-to-add）以便 Nix flake 求值可见。
- 本地联调外部 flake input 使用 `--override-input <name> <path>`。
- 提交前按需运行 `nixfmt`、`nix eval`、`nix build` 或 `nix flake check` 验证求值与构建通过。
