{ lib, pkgs, ... }:
pkgs.writeTextDir "model-catalog.json" (
  builtins.toJSON {
    schemaVersion = 2;
    inherit (import ./model-defaults.nix) defaultModel;
    vendors = {
      google = {
        en = "Google";
        zh-CN = "Google";
        order = 1;
      };
      deepseek = {
        en = "DeepSeek";
        zh-CN = "深度求索";
        order = 2;
      };
      openai = {
        en = "OpenAI";
        zh-CN = "OpenAI";
        order = 3;
      };
      anthropic = {
        en = "Anthropic";
        zh-CN = "Anthropic";
        order = 4;
      };
      bytedance = {
        en = "ByteDance";
        zh-CN = "字节跳动";
        order = 5;
      };
      zhipu = {
        en = "Zhipu AI";
        zh-CN = "智谱";
        order = 6;
      };
      alibaba = {
        en = "Alibaba Qwen";
        zh-CN = "阿里通义千问";
        order = 7;
      };
      moonshot = {
        en = "Moonshot AI";
        zh-CN = "月之暗面";
        order = 8;
      };
      minimax = {
        en = "MiniMax";
        zh-CN = "MiniMax";
        order = 9;
      };
      tencent = {
        en = "Tencent Hunyuan";
        zh-CN = "腾讯混元";
        order = 10;
      };
      xai = {
        en = "xAI";
        zh-CN = "xAI";
        order = 11;
      };
      meta = {
        en = "Meta";
        zh-CN = "Meta";
        order = 12;
      };
      mistral = {
        en = "Mistral AI";
        zh-CN = "Mistral AI";
        order = 13;
      };
      stepfun = {
        en = "StepFun";
        zh-CN = "阶跃星辰";
        order = 14;
      };
    };
    models =
      import ./model-pricing.nix
      |> lib.imap0 (
        order: pricing:
        let
          provider = pricing.provider or "cliproxyapi";
          reasoning = pricing.reasoning or false;
          thinking = pricing.thinking or { };
        in
        lib.nameValuePair "${provider}/${pricing.model}" (
          builtins.removeAttrs pricing [
            "omp-override"
            "context-window"
            "max-tokens"
            "thinking"
            "thinking-level-map"
            "supports-fast-mode"
            "provider"
          ]
          // {
            inherit provider order reasoning;
            id = pricing.model;
            name = pricing.name or pricing.model;
            thinkingLevels =
              if !reasoning then
                [ "off" ]
              else
                [ "auto" ]
                ++ lib.optional (
                  !(thinking.requires-effort or false) || (thinking.suppress-when-off or false)
                ) "off"
                ++ (thinking.efforts or [ ]);
            supportsFastMode = pricing.supports-fast-mode or false;
            input-modalities = pricing.input-modalities or [ "text" ];
          }
          // lib.optionalAttrs (pricing ? context-window) {
            contextWindow = pricing.context-window;
          }
          // lib.optionalAttrs (pricing ? max-tokens) {
            maxTokens = pricing.max-tokens;
          }
          // lib.optionalAttrs (pricing ? thinking-level-map) {
            thinkingLevelMap = pricing.thinking-level-map;
          }
        )
      )
      |> lib.listToAttrs;
  }
)
