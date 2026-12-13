{ lib, pkgs, ... }:
pkgs.writeText "model-catalog.json" (
  builtins.toJSON {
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
    models = lib.listToAttrs (
      lib.imap0 (
        order: pricing: lib.nameValuePair "cliproxyapi/${pricing.model}" (pricing // { inherit order; })
      ) (import ./model-pricing.nix)
    );
  }
)
