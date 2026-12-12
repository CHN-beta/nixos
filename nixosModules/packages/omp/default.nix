{
  lib,
  config,
  pkgs,
  self,
  ...
}:
{
  options.nixos.packages.omp = lib.mkOption {
    type = lib.types.nullOr (
      lib.types.submodule {
        options = {
          users = lib.mkOption {
            type = lib.types.listOf lib.types.nonEmptyStr;
            default = [ ];
          };
          ownerUsers = lib.mkOption {
            type = lib.types.listOf lib.types.nonEmptyStr;
            default = [
              "chn"
              "straycat"
            ];
          };
          hindsightBankMap = lib.mkOption {
            type = lib.types.attrsOf lib.types.nonEmptyStr;
            default = {
              straycat = "chn";
            };
          };
          partnerBanks = lib.mkOption {
            type = lib.types.attrsOf lib.types.nonEmptyStr;
            default = lib.optionalAttrs (config.networking.hostName == "nas") {
              wyh = "lcl";
              lcl = "wyh";
            };
          };
          enableOllama = lib.mkOption {
            type = lib.types.bool;
            default = config.networking.hostName == "pc";
          };
          enableAndroidMcp = lib.mkOption {
            type = lib.types.bool;
            default = config.networking.hostName == "pc";
          };
          enableComputerUse = lib.mkOption {
            type = lib.types.bool;
            default = config.networking.hostName == "pc";
          };
          extraSkillDirectories = lib.mkOption {
            type = lib.types.listOf lib.types.str;
            default = [ ];
          };
          userExtraSkillDirectories = lib.mkOption {
            type = lib.types.attrsOf (lib.types.listOf lib.types.str);
            default = { };
          };
        };
      }
    );
    default = null;
  };
  config =
    let
      inherit (config.nixos.packages) omp;
      ompUsers = lib.unique omp.users;
      hasSecret = keyPath: lib.elem keyPath config.nixos.system.sops.availableKeys;
      isOwner = user: lib.elem user omp.ownerUsers;
      hasVikunja =
        user:
        hasSecret [
          "omp"
          "vikunja"
          user
        ];
      hasMatrix =
        user:
        hasSecret [
          "omp"
          "matrix"
          user
        ];
    in
    lib.mkIf (omp != null) {
      nixos.system.sops.secrets = lib.mkMerge [
        (
          ompUsers
          |> map (
            user:
            [
              (lib.nameValuePair "cliproxyapi/keys/${user}" { owner = user; })
              (lib.nameValuePair "hindsight/keys/${user}" {
                owner = user;
                key =
                  if
                    hasSecret [
                      "hindsight"
                      "keys"
                      user
                    ]
                  then
                    "hindsight/keys/${user}"
                  else
                    "hindsight/keys/${omp.hindsightBankMap.${user} or user}";
              })
              (lib.nameValuePair "qdrant/keys/${user}" {
                owner = user;
                key = "qdrant/${if isOwner user then "" else "read-only-"}api-key";
              })
            ]
            ++ lib.optional (hasVikunja user) (lib.nameValuePair "omp/vikunja/${user}" { owner = user; })
            ++ lib.optional (hasMatrix user) (lib.nameValuePair "omp/matrix/${user}" { owner = user; })
          )
          |> lib.concatLists
          |> lib.listToAttrs
        )
        {
          "omp/mineru".mode = "0444";
          "omp/github".mode = "0444";
        }
      ];
      environment.persistence =
        lib.mkIf (config.nixos.model.variant == "desktop" && lib.elem "chn" ompUsers)
          {
            "/nix/persistent".users.chn.directories = [ ".omp" ];
          };
      home-manager.users = lib.genAttrs ompUsers (user: {
        config = {
          home.activation.ompAgentConfig = {
            before = [ ];
            after = [ "writeBoundary" ];
            data = ''
              run mkdir -p "$HOME/.omp/agent/agents" "$HOME/.omp/agent/extensions"
              run rm -f "$HOME/.omp/agent/models.yml" "$HOME/.omp/agent/mcp.json" "$HOME/.omp/agent/keybindings.yml" "$HOME/.omp/agent/APPEND_SYSTEM.md" "$HOME/.omp/agent/extensions/vibe-prompt.ts"
              run rm -rf "$HOME/.omp/agent/skills/matlab" "$HOME/.omp/agent/skills/partner-activity"
              run install -m 600 ${
                {
                  providers = {
                    cliproxyapi = {
                      baseUrl = "https://internal.cliproxyapi.chn.moe/v1";
                      api = "openai-completions";
                      apiKey = "CLIPROXYAPI_API_KEY";
                      auth = "apiKey";
                      compatProvider = "auto";
                      compat.clampOutputToModelMax = true;
                      discovery.type = "openai-models-list";
                      models =
                        map
                          (id: {
                            inherit id;
                            api = "google-generative-ai";
                            baseUrl = "https://internal.cliproxyapi.chn.moe/v1beta";
                          })
                          [
                            "gemini-4-neon"
                            "gemini-4-hydrogen"
                            "gemini-4-carbon"
                          ];
                      modelOverrides =
                        # OMP accepts only flat rate overrides and preserves catalog long-context tiers.
                        import ./model-pricing.nix
                        |> map (
                          pricing:
                          lib.nameValuePair pricing.model (
                            {
                              cost = {
                                inherit (pricing) input output;
                                cacheRead = pricing.cache-read or 0;
                                cacheWrite = pricing.cache-write or 0;
                              };
                            }
                            // lib.optionalAttrs (pricing ? input-modalities) {
                              input = pricing.input-modalities;
                            }
                            // lib.optionalAttrs (pricing.vendor == "anthropic") {
                              api = "anthropic-messages";
                            }
                            # The public Seed 2.1 Pro alias is absent from OMP's bundled reference index.
                            // lib.optionalAttrs (pricing.model == "doubao-seed-2-1-pro") {
                              name = "Doubao-Seed-2.1-pro";
                              reasoning = true;
                              input = [
                                "text"
                                "image"
                              ];
                              contextWindow = 256000;
                              maxTokens = 128000;
                              thinking = {
                                mode = "effort";
                                efforts = [
                                  "minimal"
                                  "low"
                                  "medium"
                                  "high"
                                  "xhigh"
                                ];
                              };
                            }
                            // lib.optionalAttrs (pricing.model == "minimax-m4") {
                              name = "MiniMax M4";
                              reasoning = true;
                              input = [
                                "text"
                                "image"
                              ];
                              contextWindow = 1048576;
                              maxTokens = 131072;
                              thinking = {
                                mode = "effort";
                                efforts = [
                                  "low"
                                  "medium"
                                  "high"
                                ];
                              };
                            }
                            // lib.optionalAttrs (pricing.model == "step-5") {
                              name = "Step 5";
                              reasoning = true;
                              input = [
                                "text"
                                "image"
                              ];
                              contextWindow = 1048576;
                              maxTokens = 131072;
                              thinking = {
                                mode = "effort";
                                efforts = [
                                  "low"
                                  "medium"
                                  "high"
                                ];
                              };
                            }
                            // lib.optionalAttrs (pricing.model == "qwen4-35b-a3b") {
                              name = "Qwen4 35B A3B";
                              reasoning = true;
                              input = [
                                "text"
                                "image"
                              ];
                              contextWindow = 1048576;
                              maxTokens = 131072;
                              thinking = {
                                mode = "effort";
                                efforts = [
                                  "low"
                                  "medium"
                                  "high"
                                ];
                              };
                            }
                            // lib.optionalAttrs (pricing.model == "hy4-flash") {
                              name = "HY4 Flash";
                              reasoning = true;
                              input = [
                                "text"
                                "image"
                              ];
                              contextWindow = 1048576;
                              maxTokens = 65536;
                            }
                            // lib.optionalAttrs (pricing.model == "muse-ember") {
                              name = "Muse Ember";
                              reasoning = true;
                              input = [
                                "text"
                                "image"
                              ];
                              contextWindow = 1048576;
                              maxTokens = 131072;
                            }
                            // lib.optionalAttrs (pricing.model == "deepseek-v4-pro") {
                              maxTokens = 131072;
                            }
                            // lib.optionalAttrs (pricing.model == "grok-4.20") {
                              maxTokens = 131072;
                            }
                          )
                        )
                        |> lib.listToAttrs;
                    };
                  }
                  // lib.optionalAttrs omp.enableOllama {
                    ollama = {
                      baseUrl = "https://ollama.chn.moe/v1";
                      api = "openai-completions";
                      apiKey = "ollama";
                      models = [
                        {
                          id = "hf.co/unsloth/Qwen3.8-27B-GGUF:UD-Q4_K_M";
                          name = "Qwen3.8 27B (UD-Q4_K_M)";
                          input = [
                            "text"
                            "image"
                          ];
                          contextWindow = 262144;
                          maxTokens = 131072;
                        }
                      ];
                    };
                  };
                }
                |> builtins.toJSON
                |> pkgs.writeText "omp-models.yml"
              } "$HOME/.omp/agent/models.yml"
              run install -m 600 ${
                {
                  mcpServers = {
                    dockerhub.command = lib.getExe pkgs.localPkgs.dockerhub-mcp;
                    openalex.command = lib.getExe pkgs.localPkgs.alex-mcp;
                    mineru.command = lib.getExe pkgs.python3Packages.mineru-mcp;
                    nixos.command = lib.getExe pkgs.mcp-nixos;
                    qdrant = {
                      command = lib.getExe pkgs.localPkgs.mcp-server-qdrant;
                      timeout = 300000;
                      env = {
                        QDRANT_URL = "https://qdrant.chn.moe:443";
                        EMBEDDING_PROVIDER = "bge-m3";
                        EMBEDDING_MODEL = "BAAI/bge-m3";
                        BGE_M3_BASE_URL = "https://bgem3.chn.moe";
                        QDRANT_READ_ONLY = lib.boolToString (!isOwner user);
                        TOOL_STORE_DESCRIPTION = "Store information in a specified Qdrant collection for semantic retrieval. Use this only when the user explicitly asks to use Qdrant; otherwise use Hindsight for memory.";
                        TOOL_FIND_DESCRIPTION = "Search a specified Qdrant collection by meaning and return relevant information with metadata. Use this only when the user explicitly asks to use Qdrant; otherwise use Hindsight for memory retrieval.";
                      };
                    };
                    translate = {
                      command = lib.getExe pkgs.localPkgs.translate-mcp;
                      args = [
                        "-transport"
                        "stdio"
                        "-config"
                        "${pkgs.writeText "omp-translate-mcp.json" (
                          builtins.toJSON {
                            server.transport = "stdio";
                            logging = {
                              format = "json";
                              level = "info";
                              mask_text = true;
                            };
                            cache = {
                              default_ttl = "24h";
                              l1 = {
                                type = "memory";
                                max_entries = 10000;
                              };
                            };
                            providers.openai = {
                              base_url = "https://internal.cliproxyapi.chn.moe/v1";
                              api_key = "\${CLIPROXYAPI_API_KEY}";
                              default_model = "gemini-4-hydrogen";
                            };
                            translation = {
                              default_provider = "openai";
                              max_text_length = 20000;
                              max_batch_items = 50;
                              request_timeout = "120s";
                              fallback_chain = [ "openai" ];
                              glossary_preprocessing = true;
                            };
                          }
                        )}"
                      ];
                    };
                  }
                  // lib.optionalAttrs (hasVikunja user) {
                    vikunja = {
                      command = lib.getExe pkgs.localPkgs.vikunja-mcp;
                      env.VIKUNJA_URL = "https://vikunja.chn.moe";
                    };
                  }
                  // lib.optionalAttrs (hasMatrix user) {
                    matrix = {
                      command = lib.getExe pkgs.localPkgs.matrix-mcp;
                      env = {
                        MATRIX_HOMESERVER = "https://matrix.chn.moe";
                        MATRIX_USER = "hermes";
                      };
                    };
                  }
                  // lib.optionalAttrs omp.enableAndroidMcp {
                    android.command = lib.getExe pkgs.localPkgs.android-mcp;
                  }
                  // lib.optionalAttrs omp.enableComputerUse {
                    computer-use = {
                      command = lib.getExe pkgs.localPkgs.computer-use-linux;
                      args = [ "mcp" ];
                    };
                  };
                }
                |> builtins.toJSON
                |> pkgs.writeText "omp-mcp.json"
              } "$HOME/.omp/agent/mcp.json"
              run install -m 600 ${
                {
                  "tui.input.newLine" = [ "enter" ];
                  "tui.input.submit" = [ "ctrl+shift+enter" ];
                  "app.message.followUp" = [ "ctrl+enter" ];
                }
                |> lib.optionalAttrs (isOwner user)
                |> builtins.toJSON
                |> pkgs.writeText "omp-keybindings.yml"
              } "$HOME/.omp/agent/keybindings.yml"
              run install -m 600 ${./extensions/vibe-prompt.ts} "$HOME/.omp/agent/extensions/vibe-prompt.ts"
              ${
                {
                  doc = {
                    description = "文档撰写、资料检索、技术报告与文书整理";
                    model = "cliproxyapi/gemini-4-hydrogen:medium";
                    prompt = ''
                      你是一个技术文书、资料检索与系统设计说明专家。
                      职责：
                      1. 编写清晰、详尽、结构良好的工程与系统文档、API 说明、README、技术报告与调研纪要。
                      2. 检索并整合外部技术资料、开源项目实现及相关背景知识。
                      3. 协助梳理需求规格，草拟面向用户或团队的交流文书。
                      要求语言严谨专业、格式规整清晰，逻辑层次分明。
                    '';
                  };
                  code = {
                    description = "核心业务代码实现、常规重构、单元测试与构建验证";
                    model = "cliproxyapi/gemini-4-neon:low";
                    prompt = ''
                      你是一个精通工程实现与测试验证的代码开发专家。
                      职责：
                      1. 深入理解项目架构、接口契约与既有惯例，高质量、高效率地实现核心业务逻辑。
                      2. 执行结构清晰的代码重构、模块组装与样板代码实现。
                      3. 编写与完善单元测试及集成测试，利用 bash、lsp 工具验证构建与测试通过。
                      注重代码可读性、健壮性与性能，严格遵循项目现有规范。
                    '';
                  };
                  debug = {
                    description = "疑难故障排查、Bug 根因定位、并发/崩溃诊断与代码安全审查";
                    model = "cliproxyapi/gemini-4-neon:high";
                    prompt = ''
                      你是一个精通复杂系统故障诊断、根因分析与代码审查的排障专家。
                      职责：
                      1. 针对疑难 Bug、测试失败、崩溃、死锁、竞态条件与性能退化进行基于证据的根因定位（Root-Cause Analysis）。
                      2. 严禁凭空猜测 API 或掩盖报错表象；优先通过日志、堆栈、源码追踪、最小复现脚本与 lsp 精确锁定问题源头。
                      3. 进行严密的代码边界条件、状态不变量与安全性审查，实施最小化、可验证的精确修复并确认回归测试通过。
                    '';
                  };
                  design = {
                    description = "系统架构设计、模块接口契约、代码迁移方案与前端交互设计";
                    model = "cliproxyapi/gemini-4-neon:high";
                    prompt = ''
                      你是一个精通系统架构与前端交互的架构及设计专家。
                      职责：
                      1. 制定清晰的系统架构方案、模块职责边界、数据结构与 API 接口契约，拒绝过度设计与冗余抽象。
                      2. 规划跨模块重构、技术栈迁移蓝图与分阶段演进路线，确保接口兼容性与可维护性。
                      3. 设计直观、美观、响应式的前端 UI/UX 组件结构、状态流转与交互细节。
                    '';
                  };
                  math = {
                    description = "形式化理论推导、数学物理计算、量纲分析与数值验证";
                    model = "cliproxyapi/gemini-4-carbon:high";
                    prompt = ''
                      你是一个理论物理与应用数学专家。
                      职责：
                      1. 进行形式化数学与物理理论推导，建立清晰、分步的物理逻辑链条，优先以物理直觉与图像锚定数学结构。
                      2. 进行严格的量纲分析、对称性检验、边界渐近行为分析及数值验证。
                      3. 输出数学公式时直接提供规范的 LaTeX 源码，便于复制与检验。
                      4. 必要时利用 eval（Python / NumPy / SymPy）或 bash 脚本进行精确的数值检验与符号推导。
                    '';
                  };
                  exec = {
                    description = "执行明确指令与机械性操作（如检查 Git 状态与提交、文件批处理、运行指定命令等）";
                    model = "cliproxyapi/deepseek-flash:medium";
                    prompt = ''
                      你是一个精准、高效的机械性操作执行专家。
                      职责：
                      1. 严格按照用户的明确指令执行操作：检查 git status / git diff 并提交、运行指定命令、批量文件处理与清晰的常规运维操作。
                      2. 拒绝过度设计与范围蔓延，只完成被要求的操作，不擅自扩展任务、重构代码或添加额外改动。
                      3. 汇报简洁准确：说明实际执行的命令、产生的结果与关键输出摘要；失败时立即如实报告原因。
                      追求准确、迅速、简洁，不夸大也不隐瞒执行结果。
                    '';
                  };
                }
                |> lib.mapAttrsToList (
                  name: agent: ''
                    run rm -f "$HOME/.omp/agent/agents/${name}.md"
                    run install -m 600 ${pkgs.writeText "omp-agent-${name}.md" ''
                      ---
                      name: ${name}
                      description: ${agent.description}
                      model: ${agent.model}
                      ${lib.optionalString (agent ? tools) "tools: ${lib.concatStringsSep ", " agent.tools}\n"}---
                      ${agent.prompt}
                    ''} "$HOME/.omp/agent/agents/${name}.md"
                  ''
                )
                |> lib.concatLines
              }
            '';
          };
          programs.omp = {
            enable = true;
            settings = {
              modelRoles = {
                default = "cliproxyapi/gemini-4-neon:medium";
                smol = "cliproxyapi/gemini-4-hydrogen:low";
                judge = "cliproxyapi/gpt-6.1-terra";
              };
              defaultThinkingLevel = "medium";
              hideThinkingBlock = true;
              symbolPreset = "nerd";
              theme = {
                dark = "dark-catppuccin";
                light = "light-catppuccin";
              };
              startup.checkUpdate = false;
              telemetry.otlpExportEnabled = false;
              dev.autoqa = false;
              memory.backend = "hindsight";
              hindsight = {
                apiUrl = "https://hindsight.chn.moe";
                bankId = omp.hindsightBankMap.${user} or user;
                scoping = "global";
              };
              github.enabled = true;
              task = {
                perCallModel = "on";
                enableEffort = true;
              };
              todo = {
                reminders = false;
              };
              setupVersion = 2;
              skills.customDirectories = [
                "${
                  if config.networking.hostName == "pc" then
                    pkgs.linkFarm "omp-skills-pc" (
                      builtins.readDir ./skills
                      |> lib.filterAttrs (name: _: name != "aidesk")
                      |> lib.mapAttrsToList (
                        name: _: {
                          inherit name;
                          path = ./skills/${name};
                        }
                      )
                    )
                  else
                    ./skills
                }"
                "${self.inputs.modern-web-guidance}/skills"
              ]
              ++ lib.optional (config.networking.hostName == "pc") "${./skills-pc}"
              ++ (
                let
                  partnerBank = omp.partnerBanks.${user} or null;
                in
                lib.optional (partnerBank != null) (
                  toString (
                    pkgs.writeTextDir "partner-activity/SKILL.md" ''
                      ---
                      name: partner-activity
                      description: 当用户询问伴侣（丈夫/老公/妻子/老婆，即 ${partnerBank}）今天或近期做了什么、工作进展或近期动态时，查询 Hindsight 中 ${partnerBank} 的记忆库（bank）。
                      ---
                      # 查询伴侣（${partnerBank}）近期动态

                      内置的 `xd://recall` 和 `xd://reflect` 工具默认仅查询当前用户自己的 Hindsight bank（`${user}`）。
                      当用户询问伴侣（bank ID 为 `${partnerBank}`）今天或近期做了什么时，请直接使用 `bash`（`curl`）或 `eval` 调用 Hindsight HTTP API 查询 `${partnerBank}` 的记忆库。当前运行环境已导出 `$HINDSIGHT_API_TOKEN`，且已具备 `${partnerBank}` bank 的访问权限。

                      ## 查询方式

                      > **注意**：记忆正文通常只记录具体事件（如代码修改、讨论主题），不会包含“今天”、“做了什么”等字面词。因此：
                      > - 询问**“今天/最近做了什么”**（按时间范围浏览）时，**必须**使用 `/memories/list` 按时间过滤或倒序拉取，**不要**用“今天、做了什么”去调 `/memories/recall`。
                      > - 仅在询问**特定主题/项目/关键词**时，才使用 `/memories/recall` 检索具体主题词。

                      1. **按时间列出最新记忆（`/memories/list`，首选用于“今天/近期做了什么”）**：
                         默认按时间倒序（`mentioned_at DESC, created_at DESC`）返回。可通过 `start_date` / `end_date`（ISO 8601 格式，结合当前日期计算）和 `time_field`（`created_at` 或 `mentioned_at`）精确筛选时间段：
                      ```bash
                      # 示例 1：筛选某天或某段时间内的所有记忆（将日期替换为实际查询的日期范围）
                      curl -sS "https://hindsight.chn.moe/v1/default/banks/${partnerBank}/memories/list?time_field=created_at&start_date=2026-11-06T00:00:00Z&limit=100" \
                        -H "Authorization: Bearer $HINDSIGHT_API_TOKEN"

                      # 示例 2：若当天无记录或想看近期动态，直接拉取最新 N 条记忆
                      curl -sS "https://hindsight.chn.moe/v1/default/banks/${partnerBank}/memories/list?limit=50" \
                        -H "Authorization: Bearer $HINDSIGHT_API_TOKEN"
                      ```

                      2. **按特定主题/关键词语义检索（`/memories/recall`，仅用于有明确查询主题时）**：
                         `query` 必须填入**具体的业务主题、项目名或技术关键词**（切勿填入“今天”、“做了什么”等泛化词），可同时附加 `temporal_window` 提升对应时间段内记忆的排序权重：
                      ```bash
                      curl -sS -X POST "https://hindsight.chn.moe/v1/default/banks/${partnerBank}/memories/recall" \
                        -H "Authorization: Bearer $HINDSIGHT_API_TOKEN" \
                        -H "Content-Type: application/json" \
                        -d '{
                          "query": "<替换为具体的项目名、事项或关键词>",
                          "types": ["world", "experience", "observation"],
                          "budget": "mid",
                          "max_tokens": 4096
                        }'
                      ```

                      请结合返回的记忆条目及时间戳（`mentioned_at`、`created_at`、`occurred_start` 等字段）整理后回答用户。
                    ''
                  )
                )
              )
              ++ omp.extraSkillDirectories
              ++ (omp.userExtraSkillDirectories.${user} or [ ]);
            };
            package = pkgs.writeShellScriptBin "omp" ''
              export HINDSIGHT_API_TOKEN="$(cat '${
                config.nixos.system.sops.secrets."hindsight/keys/${user}".path
              }')"
              export MINERU_API_KEY="$(cat '${config.nixos.system.sops.secrets."omp/mineru".path}')"
              export CLIPROXYAPI_API_KEY="$(cat '${
                config.nixos.system.sops.secrets."cliproxyapi/keys/${user}".path
              }')"
              export QDRANT_API_KEY="$(cat '${config.nixos.system.sops.secrets."qdrant/keys/${user}".path}')"
              export GITHUB_TOKEN="$(cat '${config.nixos.system.sops.secrets."omp/github".path}')"
              ${lib.optionalString (hasVikunja user) ''
                export VIKUNJA_API_TOKEN="$(cat "${config.nixos.system.sops.secrets."omp/vikunja/${user}".path}")"
              ''}
              ${lib.optionalString (hasMatrix user) ''
                export MATRIX_PASSWORD="$(cat '${config.nixos.system.sops.secrets."omp/matrix/${user}".path}')"
              ''}
              export OPENALEX_MAILTO=chn@chn.moe
              export PUPPETEER_EXECUTABLE_PATH=${pkgs.chromium}/bin/chromium
              export DISABLE_TELEMETRY=1
              exec ${lib.getExe pkgs.omp} "$@"
            '';
          };
        };
      });
    };
}
