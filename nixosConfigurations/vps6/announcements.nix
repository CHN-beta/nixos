{ lib, pkgs, ... }:
let
  # AI Desk 静态公告列表（输出至 https://aidesk.chn.moe/announcements.json）。
  # 字段约定（对应前端 frontend/lib/announcements.ts）：
  #   id          : 非空且全局唯一字符串
  #   level       : "info" | "release" | "warning" | "maintenance"
  #   placement   : "banner" | "modal" | "both" | "feed"
  #   showOnLogin : 可选 bool，是否在登录页展示
  #   pinned      : 可选 bool，是否置顶
  #   dismissible : 可选 bool，是否允许用户关闭（默认 true）
  #   publishedAt : 可选 ISO-8601 时间字符串（带时区，如 "2026-12-20T00:00:00Z" 或 "+08:00"）
  #   startsAt    : 可选 ISO-8601 生效起始时间（含）
  #   endsAt      : 可选 ISO-8601 过期时间（不含，若与 startsAt 同时存在须晚于 startsAt）
  #   title       : 标题，支持纯字符串或 { "zh-CN" = "..."; en = "..."; }
  #   summary     : 可选摘要，支持纯字符串或双语对象
  #   body        : 正文，支持纯字符串或双语对象
  #
  # 示例：
  # {
  #   id = "2026-12-office-preview";
  #   level = "release";
  #   placement = "both";
  #   showOnLogin = false;
  #   pinned = true;
  #   dismissible = true;
  #   publishedAt = "2026-12-20T08:00:00+08:00";
  #   startsAt = "2026-12-20T08:00:00+08:00";
  #   endsAt = "2026-12-27T08:00:00+08:00";
  #   title = {
  #     "zh-CN" = "支持 Office 文档在线 PDF 预览";
  #     en = "Online PDF preview for Office documents";
  #   };
  #   summary = {
  #     "zh-CN" = "现已支持直接预览 Word / PowerPoint / Excel 等 10 种 Office 文档。";
  #     en = "Direct preview is now available for 10 Office formats.";
  #   };
  #   body = {
  #     "zh-CN" = "在工作区文件树中点击 Office 文档即可自动转换为 PDF 在线预览。";
  #     en = "Click any Office file in the workspace tree to preview it as PDF.";
  #   };
  # }
  announcements = [ ];

  validLevels = [
    "info"
    "release"
    "warning"
    "maintenance"
  ];
  validPlacements = [
    "banner"
    "modal"
    "both"
    "feed"
  ];

  # 将带时区的 ISO-8601 时间字符串解析为 UTC 秒级时间戳，格式非法时返回 null。
  parseIso8601 =
    value:
    let
      m =
        if builtins.isString value then
          builtins.match "^([0-9]{4})-([0-9]{2})-([0-9]{2})T([0-9]{2}):([0-9]{2}):([0-9]{2})(\\.[0-9]+)?(Z|([+-])([0-9]{2}):([0-9]{2}))$" value
        else
          null;
    in
    if m == null then
      null
    else
      let
        toInt = lib.toIntBase10;
        year = toInt (builtins.elemAt m 0);
        month = toInt (builtins.elemAt m 1);
        day = toInt (builtins.elemAt m 2);
        hour = toInt (builtins.elemAt m 3);
        minute = toInt (builtins.elemAt m 4);
        second = toInt (builtins.elemAt m 5);
        tz = builtins.elemAt m 7;
        tzSign = builtins.elemAt m 8;
        tzHour = if tz == "Z" then 0 else toInt (builtins.elemAt m 9);
        tzMin = if tz == "Z" then 0 else toInt (builtins.elemAt m 10);
        tzOffsetSecs = (if tzSign == "-" then -1 else 1) * (tzHour * 3600 + tzMin * 60);
        # Howard Hinnant civil-from-days 逆变换（计算距 1970-01-01 的天数）
        y = year - (if month <= 2 then 1 else 0);
        era = y / 400;
        yoe = y - era * 400;
        doy = (153 * (month + (if month > 2 then -3 else 9)) + 2) / 5 + day - 1;
        doe = yoe * 365 + yoe / 4 - yoe / 100 + doy;
        days = era * 146097 + doe - 719468;
        valid =
          month >= 1
          && month <= 12
          && day >= 1
          && day <= 31
          && hour <= 23
          && minute <= 59
          && second <= 59
          && tzHour <= 23
          && tzMin <= 59;
      in
      if valid then days * 86400 + hour * 3600 + minute * 60 + second - tzOffsetSecs else null;

  ids = map (a: lib.strings.trim (a.id or "")) announcements;
in
{
  assertions = [
    {
      assertion = builtins.all (id: id != "") ids;
      message = "vps6/announcements.nix: every announcement must have a non-empty 'id'";
    }
    {
      assertion = builtins.length ids == builtins.length (lib.unique ids);
      message = "vps6/announcements.nix: announcement 'id' values must be globally unique";
    }
    {
      assertion = builtins.all (a: builtins.elem (a.level or null) validLevels) announcements;
      message = "vps6/announcements.nix: announcement 'level' must be one of: ${lib.concatStringsSep ", " validLevels}";
    }
    {
      assertion = builtins.all (a: builtins.elem (a.placement or null) validPlacements) announcements;
      message = "vps6/announcements.nix: announcement 'placement' must be one of: ${lib.concatStringsSep ", " validPlacements}";
    }
    {
      assertion = builtins.all (
        a:
        let
          hasStart = (a.startsAt or null) != null;
          hasEnd = (a.endsAt or null) != null;
          startTs = if hasStart then parseIso8601 a.startsAt else null;
          endTs = if hasEnd then parseIso8601 a.endsAt else null;
        in
        (!hasStart || startTs != null)
        && (!hasEnd || endTs != null)
        && (!(hasStart && hasEnd) || startTs < endTs)
      ) announcements;
      message = "vps6/announcements.nix: 'startsAt' and 'endsAt' must be valid ISO-8601 timestamps with timezone, and 'startsAt' must be earlier than 'endsAt'";
    }
  ];

  nixos.services.nginx.https."aidesk.chn.moe".location."= /announcements.json".static = {
    root = "${pkgs.writeTextDir "announcements.json" (
      builtins.toJSON {
        version = 1;
        inherit announcements;
      }
    )}";
    tryFiles = [
      "$uri"
      "=404"
    ];
    extraConfig = ''
      default_type application/json;
      etag on;
      add_header Cache-Control "no-cache" always;
    '';
  };
}
