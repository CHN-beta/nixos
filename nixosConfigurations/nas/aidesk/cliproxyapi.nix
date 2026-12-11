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
            model-alias.antigravity = [
              {
                name = "gemini-4-hydrogen-xhigh";
                alias = "gemini-4-hydrogen";
              }
              {
                name = "gemini-4-argon-high";
                alias = "gemini-4-argon";
              }
              {
                name = "gemini-4-carbon-high";
                alias = "gemini-4-carbon";
              }
              {
                name = "gemini-4-neon-xhigh";
                alias = "gemini-4-neon";
              }
              {
                name = "claude-opus-4-6-thinking";
                alias = "claude-opus-4-6";
              }
              {
                name = "claude-opus-5-5-high";
                alias = "claude-opus-5-5";
              }
              {
                name = "claude-sonnet-5-5-high";
                alias = "claude-sonnet-5-5";
              }
            ];
            providers = {
              aistudio.ws-auth = true;
              antigravity = { };
            };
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
            session-affinity-ttl = "1h";
            session-affinity-subagents = true;
            session-affinity-rebind-on = "quota";
            force-model-prefix = false;
            retry = {
              request-retry = 3;
              max-retry-credentials = 1;
              max-retry-interval = 30;
            };
            cooldown = {
              disable-cooling = false;
              transient-error-cooldown-seconds = -1;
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
            gemini = [
              {
                name = "aistudio";
                base-url = "https://generativelanguage.googleapis.com";
                priority = -1;
                keys = [
                  {
                    api-key._secret = config.nixos.system.sops.secrets."cliproxyapi/gemini".path;
                  }
                ];
                models = [
                  {
                    name = "gemini-4-hydrogen";
                  }
                  {
                    name = "gemini-4-argon";
                  }
                  {
                    name = "gemini-4-carbon";
                  }
                ];
              }
            ];
            openai-compatibility = [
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
                  {
                    name = "deepseek-V4-pro";
                    alias = "deepseek-v4-pro";
                  }
                ];
              }
              # {
              #   name = "4router-gemini-agy";
              #   base-url = "https://4router.net/v1";
              #   priority = -2;
              #   keys = [
              #     {
              #       api-key._secret = config.nixos.system.sops.secrets."cliproxyapi/4router-gemini-agy".path;
              #     }
              #   ];
              #   models = [
              #     {
              #       name = "gemini-4-hydrogen";
              #       alias = "gemini-4-hydrogen-agy";
              #     }
              #     {
              #       name = "gemini-4-argon";
              #       alias = "gemini-4-argon-agy";
              #     }
              #     {
              #       name = "gemini-4-carbon";
              #       alias = "gemini-4-carbon-agy";
              #     }
              #   ];
              # }
              {
                name = "4router-openai";
                base-url = "https://4router.net/v1";
                priority = -2;
                support-prompt-cache-key = true;
                keys = [
                  {
                    api-key._secret = config.nixos.system.sops.secrets."cliproxyapi/4router-openai".path;
                  }
                ];
                models = [
                  {
                    name = "gpt-5.6-luna";
                    use-max-completion-tokens = true;
                  }
                  {
                    name = "gpt-5.6-terra";
                    use-max-completion-tokens = true;
                  }
                  {
                    name = "gpt-5.6-sol";
                    use-max-completion-tokens = true;
                  }
                  {
                    name = "gpt-6-luna";
                    use-max-completion-tokens = true;
                  }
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
                ];
              }
              {
                name = "4router-anthropic";
                base-url = "https://4router.net/v1";
                priority = -2;
                keys = [
                  {
                    api-key._secret = config.nixos.system.sops.secrets."cliproxyapi/4router-anthropic".path;
                  }
                ];
                models = [
                  {
                    name = "claude-fable-5-2";
                  }
                  {
                    name = "claude-haiku-4-5-20251001";
                    alias = "claude-haiku-4-5";
                  }
                  { name = "claude-sonnet-4-6"; }
                  { name = "claude-sonnet-5"; }
                  { name = "claude-opus-4-6"; }
                  { name = "claude-opus-4-7"; }
                  { name = "claude-opus-4-8"; }
                  { name = "claude-opus-5"; }
                  {
                    name = "claude-haiku-5-5";
                  }
                  {
                    name = "claude-opus-5-5";
                  }
                  {
                    name = "claude-sonnet-5-5";
                  }
                ];
              }
              # {
              #   name = "4router-gemini-api";
              #   base-url = "https://4router.net/v1";
              #   priority = -3;
              #   keys = [
              #     {
              #       api-key._secret = config.nixos.system.sops.secrets."cliproxyapi/4router-gemini-api".path;
              #     }
              #   ];
              #   models = [
              #     {
              #       name = "gemini-4-hydrogen";
              #     }
              #     {
              #       name = "gemini-4-argon";
              #     }
              #     {
              #       name = "gemini-4-carbon";
              #     }
              #     { name = "gemini-4-neon"; }
              #   ];
              # }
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
                    name = "x-ai/grok-4.6";
                    alias = "grok-4.6";
                  }
                  {
                    name = "x-ai/grok-4.5";
                    alias = "grok-4.5";
                  }
                  {
                    name = "x-ai/grok-4.20";
                    alias = "grok-4.20";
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
              "cliproxyapi/gemini" = { };
              "cliproxyapi/deepseek" = { };
              "cliproxyapi/4router-gemini-api" = { };
              "cliproxyapi/4router-gemini-agy" = { };
              "cliproxyapi/4router-openai" = { };
              "cliproxyapi/4router-anthropic" = { };
              "cliproxyapi/tokenplus" = { };
              "cliproxyapi/openrouter" = { };
            };
          templates."cliproxyapi/postgres-dsn".content = "postgres://cliproxyapi:${
            config.nixos.system.sops.placeholder."postgresql/cliproxyapi"
          }@127.0.0.1:5432/cliproxyapi?sslmode=disable";
        };
      };
    };
}
