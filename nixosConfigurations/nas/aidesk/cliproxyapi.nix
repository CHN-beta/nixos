{
  config,
  pkgs,
  lib,
  self,
  ...
}:
{
  options.nixos.services.cliproxyapi.users = lib.mkOption {
    type = lib.types.listOf lib.types.str;
    default = [ ];
  };
  config =
    let
      inherit (config.nixos.services) cliproxyapi;
      modelPricing = import "${self}/nixosModules/packages/omp/model-pricing.nix";
      postpaidUsers = [
        "chn"
        "infra"
        "straycat"
        "wyh"
        "lcl"
        "audrey_ripple"
      ];
      billingConfig =
        user:
        if builtins.elem user postpaidUsers then
          {
            billing-mode = "postpaid";
            monthly-credit-limit = 10000;
          }
        else
          {
            billing-mode = "prepaid";
            overdraft-limit = 100;
          };
    in
    {
      services.cliproxyapi = {
        enable = true;
        settings = {
          config-version = 8;
          server = {
            host = "127.0.0.1";
            port = 8317;
            trusted-proxies = [
              "127.0.0.1"
              "::1"
            ];
            commercial-mode = false;
          };
          management = {
            allow-remote = true;
            secret-key._secret = config.nixos.system.sops.secrets."cliproxyapi/management".path;
            disable-control-panel = true;
            panel-github-repository = "https://github.com/router-for-me/Cli-Proxy-API-Management-Center";
          };
          oauth = {
            auth-dir = "/var/lib/cliproxyapi/.cli-proxy-api";
          };
          access.api-keys = lib.map (
            user:
            {
              key._secret = config.nixos.system.sops.secrets."cliproxyapi/keys/${user}".path;
              name = user;
              models =
                if
                  lib.elem user [
                    "chn"
                    "infra"
                  ]
                then
                  [ "*" ]
                else
                  map (p: p.model) modelPricing;
            }
            // billingConfig user
          ) (cliproxyapi.users ++ [ "infra" ]);
          observability = {
            logs = {
              debug = false;
              logging-to-file = false;
              logs-max-total-size-mb = 1024;
              error-logs-max-files = 10;
              request-log = true;
            };
            usage = {
              usage-statistics-enabled = true;
              redis-usage-queue-retention-seconds = 60;
              postgres-dsn._secret = config.nixos.system.sops.templates."cliproxyapi/postgres-dsn".path;
              model-pricing = map (
                p:
                {
                  inherit (p)
                    model
                    input
                    cache-read
                    output
                    ;
                }
                // lib.optionalAttrs (p ? cache-write) {
                  inherit (p) cache-write;
                }
                // lib.optionalAttrs (p ? tiers) {
                  inherit (p) tiers;
                }
              ) modelPricing;
            };
            pprof = {
              enable = false;
              addr = "127.0.0.1:8316";
            };
          };
          requests = {
            proxy-url = "socks5://127.0.0.1:10886";
            passthrough-headers = false;
            nonstream-keepalive-interval = 0;
          };
          routing = {
            strategy = "round-robin";
            session-affinity = true;
            session-affinity-ttl = "15m";
            session-affinity-subagents = true;
            session-affinity-rebind-on = "quota";
            force-model-prefix = false;
            retry = {
              request-retry = 3;
              max-retry-credentials = 0;
              max-retry-interval = 30;
            };
            cooldown = {
              disable-cooling = false;
              transient-error-cooldown-seconds = 120;
            };
          };
          credentials.concurrency = {
            cpa-heartbeat-timeout = "3s";
            cpa-cancel-bound = "5s";
            reclaim-grace = "5s";
            cleanup-interval = "5s";
            release-flush-interval = "250ms";
            release-max-backoff = "2s";
            busy-retry-min = "250ms";
            busy-retry-max = "1s";
            max-limit = 1000000;
          };
          credentials.in-flight = {
            snapshot-interval = "2s";
            stale-after = "10s";
            max-part-bytes = 262144;
            max-part-count = 64;
            max-revision-bytes = 16777216;
            max-aggregate-groups = 100000;
            max-details = 10000;
            max-string-bytes = 256;
            staging-retention = "1m";
          };
          api-keys = {
            gemini =
              let
                mkOpenoxGemini = name: priority: {
                  inherit name priority;
                  base-url = "https://cn.openox.net";
                  request-scoped-errors = [
                    {
                      status = 429;
                      match = [
                        "DAILY_LIMIT_EXCEEDED"
                        "daily usage limit exceeded"
                      ];
                      action = "continue-and-cooldown";
                      cooldown = "1h";
                      credential-scope = true;
                    }
                  ];
                  keys = [
                    {
                      api-key._secret = config.nixos.system.sops.secrets."cliproxyapi/${name}".path;
                    }
                  ];
                  models = [
                    { name = "gemini-helium"; }
                    { name = "gemini-4-hydrogen"; }
                    { name = "gemini-4-carbon"; }
                    { name = "gemini-4-neon"; }
                    { name = "gemini-3.8-flash"; }
                  ];
                };
              in
              [
                (mkOpenoxGemini "openox-gemini-lq" (-1))
                (mkOpenoxGemini "openox-gemini" (-2))
              ];
            openai-compatibility = [
              {
                name = "openox-gemini-v1";
                base-url = "https://cn.openox.net/v1";
                priority = 0;
                keys = [
                  {
                    api-key._secret = config.nixos.system.sops.secrets."cliproxyapi/openox-gemini-lq".path;
                  }
                ];
                models = [
                  { name = "gemini-4-hydrogen"; }
                  { name = "gemini-4-carbon"; }
                  { name = "gemini-4-neon"; }
                  { name = "gemini-3.8-flash"; }
                ];
              }
              {
                name = "deepseek";
                base-url = "https://api.deepseek.com";
                priority = -1;
                proxy-url = "direct";
                keys = [
                  {
                    api-key._secret = config.nixos.system.sops.secrets."cliproxyapi/deepseek".path;
                  }
                ];
                models = [
                  {
                    name = "deepseek-flash";
                  }
                ];
              }
              {
                name = "openox-openai";
                base-url = "https://cn.openox.net/v1";
                priority = -1;
                support-prompt-cache-key = true;
                keys = [
                  {
                    api-key._secret = config.nixos.system.sops.secrets."cliproxyapi/openox-openai".path;
                  }
                ];
                models = [
                  {
                    name = "gpt-6-sol";
                    use-max-completion-tokens = true;
                  }
                  {
                    name = "gpt-6-astra";
                    use-max-completion-tokens = true;
                  }
                  {
                    name = "gpt-6.1-terra";
                    use-max-completion-tokens = true;
                  }
                  {
                    name = "gpt-6.1-sol";
                    use-max-completion-tokens = true;
                  }
                  {
                    name = "gpt-6.2-astra";
                    use-max-completion-tokens = true;
                  }
                  {
                    name = "gpt-6.2-sol";
                    use-max-completion-tokens = true;
                  }
                  {
                    name = "gpt-6.3-astra";
                    use-max-completion-tokens = true;
                  }
                ];
              }
              {
                name = "openox-anthropic";
                base-url = "https://cn.openox.net/v1";
                priority = 0;
                keys = [
                  {
                    api-key._secret = config.nixos.system.sops.secrets."cliproxyapi/openox-anthropic".path;
                  }
                ];
                models = [
                  { name = "claude-fable-5-2"; }
                  { name = "claude-opus-5-5"; }
                  { name = "claude-sonnet-5-5"; }
                ];
              }
              {
                name = "tokenplus";
                base-url = "https://api.tokenplus.cn/v1";
                priority = -2;
                proxy-url = "direct";
                keys = [
                  {
                    api-key._secret = config.nixos.system.sops.secrets."cliproxyapi/tokenplus".path;
                  }
                ];
                models = [
                  {
                    name = "bytedance/seed-2.1-pro";
                    alias = "doubao-seed-2-1-pro";
                  }
                  {
                    name = "z-ai/glm-5.4";
                    alias = "glm-5.4";
                  }
                  {
                    name = "z-ai/glm-5.3";
                    alias = "glm-5.3";
                  }
                  {
                    name = "z-ai/glm-5.3-flash";
                    alias = "glm-5.3-flash";
                  }
                  {
                    name = "z-ai/glm-5.2";
                    alias = "glm-5.2";
                  }
                  {
                    name = "z-ai/glm-5.1";
                    alias = "glm-5.1";
                  }
                  {
                    name = "qwen/qwen4-35b-a3b";
                    alias = "qwen4-35b-a3b";
                  }
                  {
                    name = "qwen/qwen4-max";
                    alias = "qwen4-max";
                  }
                  {
                    name = "qwen/qwen-3.8-max";
                    alias = "qwen3.8-max";
                  }
                  {
                    name = "qwen/qwen-3.7-max";
                    alias = "qwen3.7-max";
                  }
                  {
                    name = "moonshot-ai/kimi-k3.1-pro";
                    alias = "kimi-k3.1-pro";
                  }
                  {
                    name = "moonshot-ai/kimi-k3";
                    alias = "kimi-k3";
                  }
                  {
                    name = "moonshot-ai/kimi-k2.7-code";
                    alias = "kimi-k2.7-code";
                  }
                  {
                    name = "minimax/m4";
                    alias = "minimax-m4";
                  }
                  {
                    name = "minimax/m3.1-flash";
                    alias = "minimax-m3.1-flash";
                  }
                  {
                    name = "minimax/m3";
                    alias = "minimax-m3";
                  }
                  {
                    name = "tencent/hy4-flash";
                    alias = "hy4-flash";
                  }
                  {
                    name = "tencent/hy4";
                    alias = "hy4";
                  }
                  {
                    name = "stepfun/step-5";
                    alias = "step-5";
                  }
                ];
              }
              {
                name = "openrouter";
                base-url = "https://openrouter.ai/api/v1";
                priority = -2;
                keys = [
                  {
                    api-key._secret = config.nixos.system.sops.secrets."cliproxyapi/openrouter".path;
                  }
                ];
                models = [
                  {
                    name = "x-ai/grok-4.7";
                    alias = "grok-4.7";
                  }
                  {
                    name = "meta/muse-ember";
                    alias = "muse-ember";
                  }
                  {
                    name = "meta-llama/llama-4-maverick";
                    alias = "llama-4-maverick";
                  }
                  {
                    name = "meta-llama/llama-4-scout";
                    alias = "llama-4-scout";
                  }
                  {
                    name = "mistralai/mistral-large-4-0";
                    alias = "mistral-large-4-0";
                  }
                  {
                    name = "mistralai/mistral-large-2512";
                    alias = "mistral-large-2512";
                  }
                  {
                    name = "mistralai/codestral-2508";
                    alias = "codestral-2508";
                  }
                ];
              }
              {
                name = "bailian";
                base-url = "https://dashscope.aliyuncs.com/compatible-mode/v1";
                priority = -1;
                proxy-url = "direct";
                keys = [
                  {
                    api-key._secret = config.nixos.system.sops.secrets."cliproxyapi/bailian".path;
                  }
                ];
                models = [
                  {
                    name = "qwen3.8-omni-flash";
                  }
                ];
              }
            ];
          };
        };
      };
      systemd.services.cliproxyapi = {
        after = [ "postgresql.service" ];
        requires = [ "postgresql.service" ];
      };
      nixos = {
        services = {
          postgresql.instances.cliproxyapi = { };
          nginx.https."internal.cliproxyapi.chn.moe" = {
            global.extraConfig = ''
              # Forward streaming responses immediately without buffering or caching.
              proxy_buffering off;
              proxy_cache off;
              proxy_request_buffering off;
              proxy_connect_timeout 10s;
            '';
            location = {
              "/".proxy.upstream = "http://127.0.0.1:8317";
              "/management.html".static.root = "${pkgs.localPkgs.cliproxyapi-management}";
            };
          };
        };
        system.sops = {
          secrets =
            lib.genAttrs' (cliproxyapi.users ++ [ "infra" ]) (
              user: lib.nameValuePair "cliproxyapi/keys/${user}" { }
            )
            // {
              "cliproxyapi/management" = { };
              "cliproxyapi/deepseek" = { };
              "cliproxyapi/openox-gemini" = { };
              "cliproxyapi/openox-gemini-lq" = { };
              "cliproxyapi/openox-openai" = { };
              "cliproxyapi/openox-anthropic" = { };
              "cliproxyapi/tokenplus" = { };
              "cliproxyapi/openrouter" = { };
              "cliproxyapi/bailian" = { };
            };
          templates."cliproxyapi/postgres-dsn".content = "postgres://cliproxyapi:${
            config.nixos.system.sops.placeholder."postgresql/cliproxyapi"
          }@127.0.0.1:5432/cliproxyapi?sslmode=disable";
        };
      };
    };
}
