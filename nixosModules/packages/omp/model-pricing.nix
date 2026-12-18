# 计价基准：人民币元 / 百万 Token（CNY / 1M）。
# Gemini：2.0 × Base USD。
# DeepSeek：官方 API 峰时人民币价格 × 1.5，不区分峰谷。
# GPT：2.0 × Base USD。
# Claude：4router ClaudeApiMix（1.8 × Base USD）价格 × 1.5，即 2.7 × Base USD。
# intelligence：Artificial Analysis Intelligence Index（四舍五入为整数）。
# speed：Artificial Analysis Output Speed（tok/s，四舍五入为整数）。
# output-tokens-per-task：AA Intelligence Index v5.0.1 完整 9/9 基准实测的单任务加权平均输出 Token 数。
# 同一厂商按发布时间从新到旧排列，供模型选择器使用。
# TokenPlus：国内模型广场当前展示的人民币报价（CNY / 1M，含公开折扣）× 1.5；不换汇。
# Qwen 的缓存命中价采用默认隐式缓存档；阶梯按输入 Token 数选择。
# 阿里云百炼：官方 API 人民币原价 × 2（不换汇）。
# OpenRouter：10 × Base USD / 1M，直接作为 CNY。
[
  # Gemini
  {
    model = "gemini-4-neon";
    name = "Gemini 4 Neon";
    input = 6;
    cache-read = 0.3;
    output = 30;
    vendor = "google";
    intelligence = 61;
    speed = 110;
    output-tokens-per-task = 141631;
    zh-hint = "氖";
    context-window = 1048576;
    max-tokens = 262144;
    reasoning = true;
    thinking = {
      mode = "google-level";
      efforts = [
        "low"
        "medium"
        "high"
        "xhigh"
      ];
      requires-effort = true;
    };
    input-modalities = [
      "text"
      "image"
      "audio"
    ];
  }
  {
    model = "gemini-4-hydrogen";
    name = "Gemini 4 Hydrogen";
    input = 3;
    cache-read = 0.15;
    output = 15;
    vendor = "google";
    intelligence = 54;
    speed = 164;
    output-tokens-per-task = 154406;
    zh-hint = "氢";
    context-window = 1048576;
    max-tokens = 262144;
    reasoning = true;
    thinking = {
      mode = "google-level";
      efforts = [
        "low"
        "medium"
        "high"
        "xhigh"
      ];
      requires-effort = true;
    };
    input-modalities = [
      "text"
      "image"
      "audio"
    ];
  }
  {
    model = "gemini-4-carbon";
    name = "Gemini 4 Carbon";
    input = 8;
    cache-read = 0.4;
    output = 40;
    vendor = "google";
    intelligence = 60;
    speed = 51;
    output-tokens-per-task = 122768;
    zh-hint = "碳";
    context-window = 1048576;
    max-tokens = 262144;
    reasoning = true;
    thinking = {
      mode = "google-level";
      efforts = [
        "low"
        "medium"
        "high"
      ];
      requires-effort = true;
    };
    input-modalities = [
      "text"
      "image"
      "audio"
    ];
  }
  {
    model = "gemini-3.8-flash";
    name = "Gemini 3.8 Flash";
    # 2026-12-31 前优惠价 $0.75 / $3.75 / $0.075 × 2（2027-01-01 起标准价为 $1.50 / $7.50 / $0.15 × 2）
    input = 1.5;
    cache-read = 0.15;
    output = 7.5;
    vendor = "google";
    intelligence = 31;
    speed = 126;
    context-window = 1048576;
    max-tokens = 65536;
    reasoning = true;
    thinking = {
      mode = "google-level";
      efforts = [
        "low"
        "medium"
        "high"
      ];
      requires-effort = true;
    };
    input-modalities = [
      "text"
      "image"
      "audio"
    ];
  }

  # DeepSeek
  {
    model = "deepseek-flash";
    name = "DeepSeek V4.1 Flash 1017";
    input = 3;
    cache-read = 0.06;
    output = 12;
    vendor = "deepseek";
    intelligence = 33;
    speed = 163;
    output-tokens-per-task = 138962;
    context-window = 1000000;
    max-tokens = 384000;
    reasoning = true;
    thinking = {
      mode = "effort";
      efforts = [
        "low"
        "medium"
        "high"
      ];
    };
    input-modalities = [
      "text"
      "image"
    ];
  }

  # OpenAI
  {
    model = "gpt-6.3-astra";
    name = "GPT-6.3 Astra";
    input = 16;
    cache-read = 0.8;
    cache-write = 20;
    output = 80;
    tiers = [
      {
        min-input-tokens = 272001;
        input = 32;
        cache-read = 1.6;
        cache-write = 40;
        output = 120;
      }
    ];
    vendor = "openai";
    intelligence = 64;
    speed = 58;
    output-tokens-per-task = 44600;
    zh-hint = "星辰";
    context-window = 272000;
    max-tokens = 128000;
    reasoning = true;
    thinking = {
      mode = "effort";
      efforts = [
        "low"
        "medium"
        "high"
        "xhigh"
        "max"
      ];
    };
    input-modalities = [
      "text"
      "image"
      "audio"
    ];
  }
  {
    model = "gpt-6.2-sol";
    name = "GPT-6.2 Sol";
    input = 4;
    cache-read = 0.2;
    cache-write = 5;
    output = 20;
    vendor = "openai";
    intelligence = 57;
    speed = 72;
    output-tokens-per-task = 40360;
    zh-hint = "太阳";
    context-window = 500000;
    max-tokens = 128000;
    reasoning = true;
    thinking = {
      mode = "effort";
      efforts = [
        "low"
        "medium"
        "high"
        "xhigh"
        "max"
      ];
    };
    input-modalities = [
      "text"
      "image"
    ];
  }
  {
    model = "gpt-6.2-astra";
    name = "GPT-6.2 Astra";
    input = 16;
    cache-read = 0.8;
    cache-write = 20;
    output = 80;
    vendor = "openai";
    intelligence = 62;
    speed = 48;
    output-tokens-per-task = 41029;
    zh-hint = "星辰";
    context-window = 272000;
    max-tokens = 128000;
    reasoning = true;
    thinking = {
      mode = "effort";
      efforts = [
        "low"
        "medium"
        "high"
        "xhigh"
        "max"
      ];
    };
    input-modalities = [
      "text"
      "image"
    ];
  }
  {
    model = "gpt-6.1-terra";
    name = "GPT-6.1 Terra";
    input = 2;
    cache-read = 0.1;
    cache-write = 2.5;
    output = 10;
    vendor = "openai";
    intelligence = 51;
    speed = 62;
    output-tokens-per-task = 59883;
    zh-hint = "大地";
    context-window = 500000;
    max-tokens = 128000;
    reasoning = true;
    thinking = {
      mode = "effort";
      efforts = [
        "low"
        "medium"
        "high"
        "xhigh"
        "max"
      ];
    };
    input-modalities = [
      "text"
      "image"
    ];
  }
  {
    model = "gpt-6.1-sol";
    name = "GPT-6.1 Sol";
    input = 4;
    cache-read = 0.2;
    cache-write = 5;
    output = 20;
    vendor = "openai";
    intelligence = 55;
    speed = 46;
    output-tokens-per-task = 67824;
    zh-hint = "太阳";
    context-window = 272000;
    max-tokens = 128000;
    reasoning = true;
    thinking = {
      mode = "effort";
      efforts = [
        "low"
        "medium"
        "high"
        "xhigh"
        "max"
      ];
    };
    input-modalities = [
      "text"
      "image"
    ];
  }
  {
    model = "gpt-6-luna";
    name = "GPT-6 Luna";
    input = 0.2;
    cache-read = 0.02;
    cache-write = 0.25;
    output = 1;
    tiers = [
      {
        min-input-tokens = 272001;
        input = 0.4;
        cache-read = 0.04;
        cache-write = 0.5;
        output = 1.5;
      }
    ];
    vendor = "openai";
    intelligence = 28;
    speed = 100;
    output-tokens-per-task = 75296;
    zh-hint = "月神";
    context-window = 272000;
    max-tokens = 128000;
    reasoning = true;
    thinking = {
      mode = "effort";
      efforts = [
        "low"
        "medium"
        "high"
        "xhigh"
        "max"
      ];
    };
    input-modalities = [
      "text"
      "image"
    ];
  }
  {
    model = "gpt-6-sol";
    name = "GPT-6 Sol";
    input = 4;
    cache-read = 0.4;
    cache-write = 5;
    output = 20;
    tiers = [
      {
        min-input-tokens = 272001;
        input = 8;
        cache-read = 0.8;
        cache-write = 10;
        output = 30;
      }
    ];
    vendor = "openai";
    intelligence = 44;
    speed = 112;
    output-tokens-per-task = 53890;
    zh-hint = "太阳";
    context-window = 272000;
    max-tokens = 128000;
    reasoning = true;
    thinking = {
      mode = "effort";
      efforts = [
        "low"
        "medium"
        "high"
        "xhigh"
        "max"
      ];
    };
    input-modalities = [
      "text"
      "image"
    ];
  }
  {
    model = "gpt-6-astra";
    name = "GPT-6 Astra";
    input = 20;
    cache-read = 2;
    cache-write = 25;
    output = 100;
    vendor = "openai";
    intelligence = 57;
    speed = 41;
    output-tokens-per-task = 51973;
    zh-hint = "星辰";
    context-window = 272000;
    max-tokens = 128000;
    reasoning = true;
    thinking = {
      mode = "effort";
      efforts = [
        "low"
        "medium"
        "high"
        "xhigh"
        "max"
      ];
    };
    input-modalities = [
      "text"
      "image"
    ];
  }

  # Claude
  {
    model = "claude-fable-5-2";
    name = "Claude Fable 5.2";
    input = 21.6;
    cache-read = 0.54;
    cache-write = 27;
    output = 108;
    vendor = "anthropic";
    intelligence = 65;
    speed = 110;
    output-tokens-per-task = 273776;
    zh-hint = "寓言";
    context-window = 1000000;
    max-tokens = 128000;
    reasoning = true;
    thinking = {
      mode = "anthropic-adaptive";
      efforts = [
        "low"
        "medium"
        "high"
        "xhigh"
        "max"
      ];
    };
    input-modalities = [
      "text"
      "image"
    ];
  }
  {
    model = "claude-haiku-5-5";
    name = "Claude Haiku 5.5";
    input = 0.27;
    cache-read = 0.027;
    cache-write = 0.3375;
    output = 1.35;
    tiers = [
      {
        min-input-tokens = 100001;
        input = 1.35;
        cache-read = 0.135;
        cache-write = 1.6875;
        output = 6.75;
      }
    ];
    vendor = "anthropic";
    intelligence = 36;
    speed = 252;
    output-tokens-per-task = 225966;
    zh-hint = "俳句";
    context-window = 100000;
    max-tokens = 128000;
    reasoning = true;
    thinking = {
      mode = "anthropic-adaptive";
      efforts = [
        "low"
        "medium"
        "high"
        "xhigh"
        "max"
      ];
    };
    input-modalities = [
      "text"
      "image"
    ];
  }
  {
    model = "claude-sonnet-5-5";
    name = "Claude Sonnet 5.5";
    input = 5.4;
    cache-read = 0.27;
    cache-write = 6.75;
    output = 27;
    vendor = "anthropic";
    intelligence = 55;
    speed = 144;
    output-tokens-per-task = 285387;
    zh-hint = "十四行诗";
    context-window = 1000000;
    max-tokens = 128000;
    reasoning = true;
    thinking = {
      mode = "anthropic-adaptive";
      efforts = [
        "low"
        "medium"
        "high"
        "xhigh"
        "max"
      ];
    };
    input-modalities = [
      "text"
      "image"
    ];
  }
  {
    model = "claude-opus-5-5";
    name = "Claude Opus 5.5";
    input = 10.8;
    cache-read = 0.54;
    cache-write = 13.5;
    output = 54;
    vendor = "anthropic";
    intelligence = 59;
    speed = 112;
    output-tokens-per-task = 173313;
    zh-hint = "巨著";
    context-window = 1000000;
    max-tokens = 128000;
    reasoning = true;
    thinking = {
      mode = "anthropic-adaptive";
      efforts = [
        "low"
        "medium"
        "high"
        "xhigh"
        "max"
      ];
    };
    input-modalities = [
      "text"
      "image"
    ];
  }

  # Doubao
  {
    model = "doubao-seed-2-1-pro";
    name = "Doubao-Seed-2.1-pro";
    vendor = "bytedance";
    input = 9;
    output = 45;
    cache-read = 1.8;
    context-window = 256000;
    max-tokens = 128000;
    reasoning = true;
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
    input-modalities = [
      "text"
      "image"
    ];
    omp-override = true;
  }

  # zhipu
  {
    model = "glm-5.4";
    name = "GLM-5.4";
    vendor = "zhipu";
    input = 10.2;
    output = 35.7;
    cache-read = 2.55;
    intelligence = 42;
    speed = 101;
    output-tokens-per-task = 79373;
    context-window = 1000000;
    max-tokens = 131072;
    reasoning = true;
    thinking = {
      mode = "effort";
      efforts = [
        "low"
        "medium"
        "high"
      ];
      requires-effort = true;
    };
    input-modalities = [
      "text"
      "image"
    ];
  }
  {
    model = "glm-5.3";
    name = "GLM-5.3";
    vendor = "zhipu";
    input = 4.8;
    output = 16.8;
    cache-read = 1.2;
    intelligence = 32;
    speed = 73;
    output-tokens-per-task = 118987;
    context-window = 1000000;
    max-tokens = 131072;
    reasoning = true;
    thinking = {
      mode = "effort";
      efforts = [
        "low"
        "medium"
        "high"
      ];
      requires-effort = true;
    };
  }
  {
    model = "glm-5.3-flash";
    name = "GLM-5.3-Flash";
    vendor = "zhipu";
    input = 0.48;
    output = 1.68;
    cache-read = 0.138;
    intelligence = 28;
    speed = 56;
    output-tokens-per-task = 134205;
    context-window = 1000000;
    max-tokens = 131072;
    reasoning = true;
    thinking = {
      mode = "effort";
      efforts = [
        "low"
        "medium"
        "high"
      ];
      requires-effort = true;
    };
    input-modalities = [
      "text"
      "image"
    ];
  }
  {
    model = "glm-5.2";
    name = "GLM-5.2";
    vendor = "zhipu";
    input = 4.8;
    output = 16.8;
    cache-read = 1.2;
    speed = 59;
    context-window = 1000000;
    max-tokens = 131072;
    reasoning = true;
    thinking = {
      mode = "effort";
      efforts = [
        "low"
        "medium"
        "high"
      ];
    };
  }
  {
    model = "glm-5.1";
    name = "GLM-5.1";
    vendor = "zhipu";
    input = 4.95;
    output = 19.8;
    cache-read = 1.0725;
    tiers = [
      {
        min-input-tokens = 32000;
        input = 6.6;
        output = 23.1;
        cache-read = 1.65;
      }
    ];
    speed = 79;
    context-window = 202752;
    max-tokens = 131072;
    reasoning = true;
    thinking = {
      mode = "effort";
      efforts = [
        "low"
        "medium"
        "high"
      ];
    };
  }

  # alibaba
  {
    model = "qwen4-35b-a3b";
    name = "Qwen4 35B A3B";
    vendor = "alibaba";
    input = 0.39;
    output = 2.34;
    cache-read = 0.0195;
    intelligence = 25;
    speed = 230;
    output-tokens-per-task = 205075;
    context-window = 1048576;
    max-tokens = 131072;
    reasoning = true;
    thinking = {
      mode = "effort";
      efforts = [
        "low"
        "medium"
        "high"
      ];
    };
    input-modalities = [
      "text"
      "image"
    ];
    omp-override = true;
  }
  {
    model = "qwen4-max";
    name = "Qwen4 Max";
    vendor = "alibaba";
    input = 7.05;
    output = 21.15;
    cache-read = 0.3525;
    intelligence = 43;
    speed = 60;
    output-tokens-per-task = 104940;
    context-window = 1000000;
    max-tokens = 262144;
    reasoning = true;
    thinking = {
      mode = "effort";
      efforts = [
        "low"
        "medium"
        "high"
      ];
    };
    input-modalities = [
      "text"
      "image"
    ];
  }
  {
    model = "qwen3.8-max";
    name = "Qwen3.8 Max";
    vendor = "alibaba";
    input = 9.45;
    output = 28.35;
    cache-read = 1.18125;
    # AA：0902 快照。
    intelligence = 34;
    speed = 59;
    output-tokens-per-task = 170794;
    context-window = 1000000;
    max-tokens = 131072;
    reasoning = true;
    thinking = {
      mode = "effort";
      efforts = [
        "low"
        "medium"
        "high"
      ];
    };
    input-modalities = [
      "text"
      "image"
    ];
  }
  {
    model = "qwen3.8-omni-flash";
    name = "Qwen3.8 Omni Flash";
    vendor = "alibaba";
    # 百炼华北 2（北京）原价 0.8 / 0.1 / 2.7 元/1M × 2。
    input = 1.6;
    cache-read = 0.2;
    output = 5.4;
    context-window = 1000000;
    max-tokens = 131072;
    reasoning = true;
    thinking = {
      mode = "effort";
      efforts = [
        "low"
        "medium"
        "xhigh"
      ];
    };
    input-modalities = [
      "text"
      "image"
      "audio"
    ];
    omp-override = true;
  }
  {
    model = "qwen3.7-max";
    name = "Qwen3.7 Max";
    vendor = "alibaba";
    input = 6.75;
    output = 20.25;
    cache-read = 0.84375;
    speed = 143;
    context-window = 1000000;
    max-tokens = 65536;
    reasoning = true;
    thinking = {
      mode = "effort";
      efforts = [
        "low"
        "medium"
        "high"
      ];
    };
  }

  # moonshot
  {
    model = "kimi-k3.1-pro";
    name = "Kimi K3.1 Pro";
    vendor = "moonshot";
    input = 12.285;
    output = 64.26;
    cache-read = 1.2285;
    intelligence = 46;
    speed = 31;
    output-tokens-per-task = 72239;
    context-window = 1048576;
    max-tokens = 131072;
    reasoning = true;
    thinking = {
      mode = "effort";
      efforts = [
        "low"
        "medium"
        "high"
      ];
      requires-effort = true;
    };
    input-modalities = [
      "text"
      "image"
    ];
  }
  {
    model = "kimi-k3";
    name = "Kimi K3";
    vendor = "moonshot";
    input = 15.75;
    output = 78.75;
    cache-read = 1.575;
    # AA 仅 Low 档有完整指数和 Token 数据。
    intelligence = 17;
    speed = 40;
    output-tokens-per-task = 39666;
    context-window = 1048576;
    max-tokens = 131072;
    reasoning = true;
    thinking = {
      mode = "effort";
      efforts = [
        "low"
        "medium"
        "high"
      ];
      requires-effort = true;
    };
    input-modalities = [
      "text"
      "image"
    ];
  }
  {
    model = "kimi-k2.7-code";
    name = "Kimi K2.7 Code";
    vendor = "moonshot";
    input = 4.875;
    output = 20.25;
    cache-read = 1.95;
    speed = 50;
    context-window = 262144;
    max-tokens = 262144;
    reasoning = true;
    thinking = {
      mode = "effort";
      efforts = [
        "low"
        "medium"
        "high"
      ];
    };
    input-modalities = [
      "text"
      "image"
    ];
  }

  # minimax
  {
    model = "minimax-m4";
    name = "MiniMax M4";
    vendor = "minimax";
    input = 7.5;
    output = 30;
    cache-read = 0.45;
    intelligence = 47;
    speed = 150;
    output-tokens-per-task = 148699;
    context-window = 1048576;
    max-tokens = 131072;
    reasoning = true;
    thinking = {
      mode = "effort";
      efforts = [
        "low"
        "medium"
        "high"
      ];
    };
    input-modalities = [
      "text"
      "image"
    ];
    omp-override = true;
  }
  {
    model = "minimax-m3.1-flash";
    name = "MiniMax-M3.1-Flash";
    vendor = "minimax";
    input = 1.5;
    output = 6;
    cache-read = 0.15;
    intelligence = 29;
    speed = 120;
    output-tokens-per-task = 138176;
    context-window = 1000000;
    max-tokens = 524288;
    reasoning = true;
    thinking = {
      mode = "effort";
      efforts = [
        "low"
        "medium"
        "high"
      ];
    };
    input-modalities = [
      "text"
      "image"
    ];
  }
  {
    model = "minimax-m3";
    name = "MiniMax-M3";
    vendor = "minimax";
    input = 3.15;
    output = 12.6;
    cache-read = 0.63;
    intelligence = 19;
    speed = 79;
    output-tokens-per-task = 91452;
    context-window = 1000000;
    max-tokens = 128000;
    reasoning = true;
    thinking = {
      mode = "effort";
      efforts = [
        "low"
        "medium"
        "high"
      ];
    };
    input-modalities = [
      "text"
      "image"
    ];
  }

  # Tencent
  {
    model = "hy4-flash";
    name = "HY4 Flash";
    vendor = "tencent";
    input = 0.45;
    output = 1.8;
    cache-read = 0.018;
    context-window = 1048576;
    max-tokens = 65536;
    reasoning = true;
    thinking = {
      mode = "effort";
      efforts = [
        "low"
        "medium"
        "high"
      ];
    };
    input-modalities = [
      "text"
      "image"
    ];
    omp-override = true;
  }
  {
    model = "hy4";
    name = "hy4";
    vendor = "tencent";
    input = 5.4;
    output = 16.2;
    cache-read = 0.27;
    intelligence = 35;
    speed = 92;
    output-tokens-per-task = 78058;
    context-window = 1048576;
    max-tokens = 65536;
    reasoning = true;
    thinking = {
      mode = "effort";
      efforts = [
        "low"
        "medium"
        "high"
      ];
    };
    input-modalities = [
      "text"
      "image"
    ];
  }

  # xai
  {
    model = "grok-4.7";
    name = "Grok 4.7";
    vendor = "xai";
    input = 20;
    output = 60;
    cache-read = 5;
    intelligence = 35;
    speed = 69;
    output-tokens-per-task = 104531;
    context-window = 500000;
    max-tokens = 500000;
    reasoning = true;
    thinking = {
      mode = "effort";
      efforts = [
        "low"
        "medium"
        "high"
      ];
    };
    input-modalities = [
      "text"
      "image"
    ];
  }

  # meta
  {
    model = "muse-ember";
    name = "Muse Ember";
    vendor = "meta";
    input = 1;
    output = 5;
    cache-read = 0.04;
    intelligence = 36;
    speed = 334;
    output-tokens-per-task = 84482;
    context-window = 1048576;
    max-tokens = 131072;
    reasoning = true;
    thinking = {
      mode = "effort";
      efforts = [
        "low"
        "medium"
        "high"
      ];
    };
    input-modalities = [
      "text"
      "image"
    ];
    omp-override = true;
  }
  {
    model = "llama-4-maverick";
    name = "Llama 4 Maverick";
    vendor = "meta";
    input = 3.5;
    output = 10;
    cache-read = 1.7;
    speed = 150;
    context-window = 1048576;
    max-tokens = 65536;
    reasoning = true;
    thinking = {
      mode = "effort";
      efforts = [
        "low"
        "medium"
        "high"
      ];
    };
    input-modalities = [
      "text"
      "image"
    ];
  }
  {
    model = "llama-4-scout";
    name = "Llama 4 Scout";
    vendor = "meta";
    input = 1;
    output = 3;
    cache-read = 0;
    speed = 95;
    context-window = 1310720;
    max-tokens = 16384;
    reasoning = true;
    thinking = {
      mode = "effort";
      efforts = [
        "low"
        "medium"
        "high"
      ];
    };
    input-modalities = [
      "text"
      "image"
    ];
  }

  # mistral
  {
    model = "mistral-large-4-0";
    name = "Mistral Large 4";
    vendor = "mistral";
    input = 7;
    output = 21;
    cache-read = 0.7;
    intelligence = 26;
    speed = 57;
    output-tokens-per-task = 81951;
    context-window = 1000000;
    max-tokens = 32768;
    reasoning = true;
    thinking = {
      mode = "effort";
      efforts = [
        "low"
        "medium"
        "high"
      ];
    };
    input-modalities = [
      "text"
      "image"
    ];
  }
  {
    model = "mistral-large-2512";
    name = "Mistral Large 3";
    vendor = "mistral";
    input = 5;
    output = 15;
    cache-read = 0.5;
    # AA 将 2512 版本列为 Mistral Large 3。
    speed = 64;
    context-window = 262144;
    max-tokens = 262144;
    reasoning = true;
    thinking = {
      mode = "effort";
      efforts = [
        "low"
        "medium"
        "high"
      ];
    };
    input-modalities = [
      "text"
      "image"
    ];
  }
  {
    model = "codestral-2508";
    name = "Codestral 25.08";
    vendor = "mistral";
    input = 3;
    output = 9;
    cache-read = 0.3;
    context-window = 256000;
    max-tokens = 8192;
    reasoning = true;
    thinking = {
      mode = "effort";
      efforts = [
        "low"
        "medium"
        "high"
      ];
    };
  }

  # stepfun
  {
    model = "step-5";
    name = "Step 5";
    vendor = "stepfun";
    input = 7.875;
    output = 22.5;
    cache-read = 0.7875;
    intelligence = 40;
    speed = 117;
    output-tokens-per-task = 53184;
    context-window = 1048576;
    max-tokens = 131072;
    reasoning = true;
    thinking = {
      mode = "effort";
      efforts = [
        "low"
        "medium"
        "high"
      ];
    };
    input-modalities = [
      "text"
      "image"
    ];
    omp-override = true;
  }
]
