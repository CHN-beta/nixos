# 计价基准：人民币元 / 百万 Token（CNY / 1M）。
# Gemini：3.0 × Base USD。
# DeepSeek：官方 API 峰时人民币价格 × 1.5，不区分峰谷。
# GPT：1.5 × Base USD。
# Claude：4router ClaudeApiMix（1.8 × Base USD）价格 × 1.5，即 2.7 × Base USD。
# intelligence：Artificial Analysis Intelligence Index（四舍五入为整数）。
# speed：Artificial Analysis Output Speed（tok/s，四舍五入为整数）。
# AA 综合指数与单任务输出 Token 数已切至 AA v5.1；未跑满 v5.1 的历史模型保留 v5.0.1 数据。
# output-tokens-per-task：AA 完整 9/9 基准实测的单任务加权平均输出 Token 数。
# benchmarks：优先使用 AA 同名实测项，其余取 Aidesk 已收录的成绩；无 HLE 全集成绩时标注 HLE-Diamond。
# 同一厂商按发布时间从新到旧排列，供模型选择器使用。
# TokenPlus：国内模型广场当前展示的人民币报价（CNY / 1M，含公开折扣）× 1.5；不换汇。
# Qwen 的缓存命中价采用默认隐式缓存档；阶梯按输入 Token 数选择。
# 阿里云百炼：官方 API 人民币原价 × 2（不换汇）。
# OpenRouter：10 × Base USD / 1M，直接作为 CNY。
[
  # Gemini
  {
    model = "gemini-helium";
    name = "Gemini Helium";
    input = 4.5;
    cache-read = 0.225;
    output = 22.5;
    vendor = "google";
    release-date = "2026-12-18";
    intelligence = 55;
    speed = 244;
    output-tokens-per-task = 165826;
    benchmarks = {
      aaIntelligenceV5 = 55;
      # HLE-Diamond
      hle = 64.7;
    };
    zh-hint = "氦";
    context-window = 1048576;
    max-tokens = 262144;
    reasoning = true;
    thinking = {
      mode = "google-level";
      efforts = [
        "minimal"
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
    model = "gemini-4-neon";
    name = "Gemini 4 Neon";
    input = 9;
    cache-read = 0.45;
    output = 45;
    vendor = "google";
    release-date = "2026-11-18";
    intelligence = 59;
    speed = 131;
    output-tokens-per-task = 157912;
    benchmarks = {
      aaIntelligenceV5 = 59;
      codingIndex = 86.9;
      lmarenaTextEn = 1511;
      frontierMathT13 = 91.2;
      # HLE-Diamond
      hle = 71.3;
    };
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
    input = 4.5;
    cache-read = 0.225;
    output = 22.5;
    vendor = "google";
    release-date = "2026-11-12";
    intelligence = 50;
    speed = 213;
    output-tokens-per-task = 168816;
    benchmarks = {
      aaIntelligenceV5 = 50;
      codingIndex = 77.9;
      lmarenaTextEn = 1498;
      frontierMathT13 = 88.1;
      gpqaDiamond = 97.0;
      # HLE-Diamond
      hle = 58.8;
    };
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
    input = 12;
    cache-read = 0.6;
    output = 60;
    vendor = "google";
    release-date = "2026-10-28";
    intelligence = 55;
    speed = 93;
    output-tokens-per-task = 133744;
    benchmarks = {
      aaIntelligenceV5 = 55;
      codingIndex = 86.6;
      lmarenaTextEn = 1531;
      frontierMathT13 = 90.5;
      gpqaDiamond = 97.0;
      # HLE-Diamond
      hle = 69.1;
    };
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
    # 2026-12-31 前优惠价 $0.75 / $3.75 / $0.075 × 3（2027-01-01 起标准价为 $1.50 / $7.50 / $0.15 × 3）
    input = 2.25;
    cache-read = 0.225;
    output = 11.25;
    vendor = "google";
    release-date = "2026-09-02";
    intelligence = 31;
    speed = 126;
    benchmarks = {
      aaIntelligenceV5 = 31;
      gpqaDiamond = 95.3;
      hle = 47.8;
      mmmuPro = 85.6;
    };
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
    release-date = "2026-10-17";
    intelligence = 31;
    speed = 221;
    output-tokens-per-task = 156486;
    benchmarks = {
      aaIntelligenceV5 = 31;
      codingIndex = 66.8;
      lmarenaTextEn = 1473;
      frontierMathT13 = 71.2;
      gpqaDiamond = 90.9;
      hle = 43.3;
      mmmuPro = 80.6;
    };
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
    input = 12;
    cache-read = 0.6;
    cache-write = 15;
    output = 60;
    tiers = [
      {
        min-input-tokens = 272001;
        input = 24;
        cache-read = 1.2;
        cache-write = 30;
        output = 90;
      }
    ];
    vendor = "openai";
    release-date = "2026-12-11";
    intelligence = 61;
    speed = 56;
    output-tokens-per-task = 52586;
    benchmarks = {
      aaIntelligenceV5 = 61;
      # HLE-Diamond
      hle = 73.9;
      mmmuPro = 88.5;
    };
    zh-hint = "星辰";
    context-window = 1050000;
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
    input = 3;
    cache-read = 0.15;
    cache-write = 3.75;
    output = 15;
    tiers = [
      {
        min-input-tokens = 272001;
        input = 6;
        cache-read = 0.3;
        cache-write = 7.5;
        output = 22.5;
      }
    ];
    vendor = "openai";
    release-date = "2026-11-17";
    intelligence = 54;
    speed = 69;
    output-tokens-per-task = 45378;
    benchmarks = {
      aaIntelligenceV5 = 54;
      codingIndex = 83.2;
      lmarenaTextEn = 1421;
      frontierMathT13 = 92.6;
      gpqaDiamond = 96.0;
      # HLE-Diamond
      hle = 64.0;
    };
    zh-hint = "太阳";
    context-window = 1050000;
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
    input = 12;
    cache-read = 0.6;
    cache-write = 15;
    output = 60;
    tiers = [
      {
        min-input-tokens = 272001;
        input = 24;
        cache-read = 1.2;
        cache-write = 30;
        output = 90;
      }
    ];
    vendor = "openai";
    release-date = "2026-11-17";
    intelligence = 62;
    speed = 48;
    output-tokens-per-task = 41029;
    benchmarks = {
      aaIntelligenceV5 = 62.2;
      codingIndex = 86.9;
      lmarenaTextEn = 1420;
      frontierMathT13 = 92.6;
      gpqaDiamond = 97.0;
      # HLE-Diamond
      hle = 72.2;
      mmmuPro = 89.5;
    };
    zh-hint = "星辰";
    context-window = 1050000;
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
    input = 1.5;
    cache-read = 0.075;
    cache-write = 1.875;
    output = 7.5;
    tiers = [
      {
        min-input-tokens = 272001;
        input = 3;
        cache-read = 0.15;
        cache-write = 3.75;
        output = 11.25;
      }
    ];
    vendor = "openai";
    release-date = "2026-10-26";
    intelligence = 47;
    speed = 60;
    output-tokens-per-task = 66404;
    benchmarks = {
      aaIntelligenceV5 = 47;
      codingIndex = 76.6;
      lmarenaTextEn = 1431;
      frontierMathT13 = 90.9;
      hle = 46.2;
      mmmuPro = 84.7;
    };
    zh-hint = "大地";
    context-window = 1050000;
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
    input = 3;
    cache-read = 0.15;
    cache-write = 3.75;
    output = 15;
    tiers = [
      {
        min-input-tokens = 272001;
        input = 6;
        cache-read = 0.3;
        cache-write = 7.5;
        output = 22.5;
      }
    ];
    vendor = "openai";
    release-date = "2026-09-29";
    intelligence = 55;
    speed = 46;
    output-tokens-per-task = 67824;
    benchmarks = {
      aaIntelligenceV5 = 54.7;
      codingIndex = 79.8;
      lmarenaTextEn = 1454;
      frontierMathT13 = 93.7;
      hle = 52.9;
      mmmuPro = 86.0;
    };
    zh-hint = "太阳";
    context-window = 1050000;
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
    input = 3;
    cache-read = 0.3;
    cache-write = 3.75;
    output = 15;
    tiers = [
      {
        min-input-tokens = 272001;
        input = 6;
        cache-read = 0.6;
        cache-write = 7.5;
        output = 22.5;
      }
    ];
    vendor = "openai";
    release-date = "2026-09-22";
    intelligence = 44;
    speed = 112;
    output-tokens-per-task = 53890;
    benchmarks = {
      aaIntelligenceV5 = 44.1;
      codingIndex = 72.2;
      lmarenaTextEn = 1398;
      frontierMathT13 = 89.8;
      hle = 47.9;
      mmmuPro = 82.9;
    };
    zh-hint = "太阳";
    context-window = 1050000;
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
    input = 15;
    cache-read = 1.5;
    cache-write = 18.75;
    output = 75;
    tiers = [
      {
        min-input-tokens = 272001;
        input = 30;
        cache-read = 3;
        cache-write = 37.5;
        output = 112.5;
      }
    ];
    vendor = "openai";
    release-date = "2026-09-03";
    intelligence = 57;
    speed = 41;
    output-tokens-per-task = 51973;
    benchmarks = {
      aaIntelligenceV5 = 56.9;
      codingIndex = 83.8;
      lmarenaTextEn = 1449;
      frontierMathT13 = 93.7;
      gpqaDiamond = 96.1;
      hle = 54.7;
      mmmuPro = 86.9;
    };
    zh-hint = "星辰";
    context-window = 1050000;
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
    release-date = "2026-11-09";
    intelligence = 62;
    speed = 110;
    output-tokens-per-task = 333452;
    benchmarks = {
      aaIntelligenceV5 = 62;
      codingIndex = 87.5;
      lmarenaTextEn = 1472;
      frontierMathT13 = 95.1;
      gpqaDiamond = 96.0;
      hle = 74.3;
      sweBenchPro = 93.0;
    };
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
    model = "claude-sonnet-5-5";
    name = "Claude Sonnet 5.5";
    input = 5.4;
    cache-read = 0.27;
    cache-write = 6.75;
    output = 27;
    vendor = "anthropic";
    release-date = "2026-09-28";
    intelligence = 52;
    speed = 153;
    output-tokens-per-task = 347468;
    benchmarks = {
      aaIntelligenceV5 = 52;
      codingIndex = 84.3;
      lmarenaTextEn = 1478;
      frontierMathT13 = 88.8;
      hle = 55.0;
      sweBenchPro = 81.3;
    };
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
    release-date = "2026-09-22";
    intelligence = 55;
    speed = 119;
    output-tokens-per-task = 201839;
    benchmarks = {
      aaIntelligenceV5 = 55;
      codingIndex = 87.4;
      lmarenaTextEn = 1519;
      frontierMathT13 = 91.2;
      hle = 61.4;
      sweBenchPro = 89.9;
      mmmuPro = 87.7;
    };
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
    release-date = "2026-06-23";
    benchmarks = {
      hle = 55.7;
      sweBenchPro = 57.5;
      mmmuPro = 82.7;
    };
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
    release-date = "2026-12-02";
    intelligence = 37;
    speed = 103;
    output-tokens-per-task = 87171;
    benchmarks = {
      aaIntelligenceV5 = 37;
      # HLE-Diamond
      hle = 36.9;
      mmmuPro = 79.4;
    };
    input = 10.2;
    output = 35.7;
    cache-read = 2.55;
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
    release-date = "2026-08-18";
    benchmarks = {
      aaIntelligenceV5 = 31.6;
      codingIndex = 68.5;
      lmarenaTextEn = 1482;
      frontierMathT13 = 68.8;
      gpqaDiamond = 91.7;
      hle = 42.3;
    };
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
    release-date = "2026-08-26";
    intelligence = 26;
    speed = 64;
    output-tokens-per-task = 133609;
    benchmarks = {
      aaIntelligenceV5 = 26;
      codingIndex = 56.3;
      lmarenaTextEn = 1477;
      frontierMathT13 = 55.8;
      gpqaDiamond = 91.2;
      hle = 39.9;
    };
    input = 0.48;
    output = 1.68;
    cache-read = 0.138;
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
    release-date = "2026-06-16";
    benchmarks = {
      codingIndex = 61.1;
      lmarenaTextEn = 1475;
      frontierMathT13 = 59.2;
      gpqaDiamond = 89.5;
      hle = 41.1;
      sweBenchPro = 62.1;
      terminalBenchHard = 50.8;
    };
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
    release-date = "2026-04-07";
    benchmarks = {
      codingIndex = 49.2;
      lmarenaTextEn = 1475;
      frontierMathT13 = 36.8;
      gpqaDiamond = 86.8;
      hle = 30.1;
      sweBenchPro = 58.4;
      terminalBenchHard = 43.2;
    };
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
    release-date = "2026-12-04";
    intelligence = 24;
    speed = 101;
    output-tokens-per-task = 278677;
    benchmarks = {
      aaIntelligenceV5 = 24;
      # HLE-Diamond
      hle = 11.1;
      mmmuPro = 76.3;
    };
    input = 0.39;
    output = 2.34;
    cache-read = 0.0195;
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
    release-date = "2026-11-16";
    intelligence = 39;
    speed = 89;
    output-tokens-per-task = 120103;
    benchmarks = {
      aaIntelligenceV5 = 39;
      codingIndex = 74.1;
      frontierMathT13 = 78.6;
      # HLE-Diamond
      hle = 44.9;
    };
    input = 7.05;
    output = 21.15;
    cache-read = 0.3525;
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
    release-date = "2026-09-02";
    benchmarks = {
      aaIntelligenceV5 = 33.7;
      codingIndex = 67.2;
      lmarenaTextEn = 1493;
      frontierMathT13 = 74.7;
      gpqaDiamond = 92.8;
      hle = 43.1;
      sweBenchPro = 67.7;
      mmmuPro = 82.8;
    };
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
    release-date = "2026-09-18";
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
    release-date = "2026-05-19";
    benchmarks = {
      codingIndex = 54.1;
      frontierMathT13 = 64.6;
      gpqaDiamond = 92.3;
      hle = 40.5;
      sweBenchPro = 60.6;
      sweBenchVerified = 80.4;
      terminalBenchHard = 50.8;
    };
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
    release-date = "2026-10-23";
    intelligence = 43;
    speed = 37;
    output-tokens-per-task = 81184;
    benchmarks = {
      aaIntelligenceV5 = 43;
      codingIndex = 78.9;
      lmarenaTextEn = 1469;
      gpqaDiamond = 94.2;
      hle = 52.5;
      mmmuPro = 83.9;
    };
    input = 12.285;
    output = 64.26;
    cache-read = 1.2285;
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
    release-date = "2026-07-16";
    benchmarks = {
      aaIntelligenceV5 = 17.4;
      codingIndex = 61.4;
      lmarenaTextEn = 1479;
      frontierMathT13 = 72.2;
      gpqaDiamond = 93.5;
      hle = 46.9;
      mmmuPro = 80.5;
    };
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
    release-date = "2026-06-12";
    benchmarks = {
      codingIndex = 53.4;
      frontierMathT13 = 54.0;
      gpqaDiamond = 89.6;
      hle = 35.0;
      terminalBenchHard = 44.7;
    };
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
    release-date = "2026-12-03";
    intelligence = 43;
    speed = 84;
    output-tokens-per-task = 174446;
    benchmarks = {
      aaIntelligenceV5 = 43;
      # HLE-Diamond
      hle = 43.7;
      mmmuPro = 81.4;
    };
    input = 7.5;
    output = 30;
    cache-read = 0.45;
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
    release-date = "2026-10-19";
    benchmarks = {
      aaIntelligenceV5 = 29.1;
      codingIndex = 55.7;
      hle = 48.0;
      mmmuPro = 79.1;
    };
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
    release-date = "2026-06-01";
    benchmarks = {
      aaIntelligenceV5 = 19.0;
      codingIndex = 33.6;
      lmarenaTextEn = 1439;
      gpqaDiamond = 92.9;
      hle = 39.0;
      sweBenchPro = 59.0;
      sweBenchVerified = 80.5;
      terminalBenchHard = 42.4;
      mmmuPro = 78.6;
    };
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
    release-date = "2026-11-16";
    intelligence = 22;
    speed = 123;
    output-tokens-per-task = 47190;
    benchmarks = {
      aaIntelligenceV5 = 22;
      # HLE-Diamond
      hle = 17.9;
      mmmuPro = 75.8;
    };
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
    release-date = "2026-11-03";
    intelligence = 32;
    speed = 99;
    output-tokens-per-task = 85663;
    benchmarks = {
      aaIntelligenceV5 = 32;
      codingIndex = 65.0;
      gpqaDiamond = 92.3;
      # HLE-Diamond
      hle = 32.7;
      sweBenchPro = 65.7;
    };
    input = 5.4;
    output = 16.2;
    cache-read = 0.27;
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
    release-date = "2026-09-21";
    intelligence = 34;
    speed = 80;
    output-tokens-per-task = 118745;
    benchmarks = {
      aaIntelligenceV5 = 34;
      codingIndex = 64.8;
      lmarenaTextEn = 1409;
      frontierMathT13 = 53.0;
      hle = 43.1;
    };
    input = 20;
    output = 60;
    cache-read = 5;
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
    release-date = "2026-11-09";
    benchmarks = {
      aaIntelligenceV5 = 36;
      # HLE-Diamond
      hle = 25.1;
    };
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
    release-date = "2025-04-05";
    benchmarks = {
      lmarenaTextEn = 1302;
      gpqaDiamond = 67.1;
      hle = 4.9;
      terminalBenchHard = 6.8;
      mmmuPro = 62.1;
    };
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
    release-date = "2025-04-05";
    benchmarks = {
      lmarenaTextEn = 1304;
      gpqaDiamond = 58.7;
      hle = 3.8;
      terminalBenchHard = 1.5;
      mmmuPro = 52.9;
    };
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
    release-date = "2026-10-29";
    intelligence = 24;
    speed = 115;
    output-tokens-per-task = 100594;
    benchmarks = {
      aaIntelligenceV5 = 24;
      codingIndex = 61.1;
      lmarenaTextEn = 1426;
      frontierMathT13 = 58.6;
      # HLE-Diamond
      hle = 17.3;
    };
    input = 7;
    output = 21;
    cache-read = 0.7;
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
    release-date = "2025-12-02";
    benchmarks = {
      gpqaDiamond = 68.0;
      hle = 4.2;
      terminalBenchHard = 15.9;
      mmmuPro = 55.7;
    };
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
    release-date = "2025-07-30";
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
    release-date = "2026-11-30";
    intelligence = 36;
    speed = 161;
    output-tokens-per-task = 62068;
    benchmarks = {
      aaIntelligenceV5 = 36;
      # HLE-Diamond
      hle = 43.5;
      mmmuPro = 76.0;
    };
    input = 7.875;
    output = 22.5;
    cache-read = 0.7875;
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
