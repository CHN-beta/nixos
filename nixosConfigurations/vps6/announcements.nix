{ pkgs, self, ... }:
let
  announcements = [
    {
      id = "2026-12-20-ui-and-pricing";
      level = "release";
      startsAt = "2026-12-20T13:37:00+08:00";
      endsAt = "2026-12-27T13:37:00+08:00";
      title = "v0.4.1更新";
      body = "优化了前端界面显示。Gemini 系列模型涨价 50%，GPT 模型降价 25%。";
    }
    # {
    #   id = "2026-12-office-preview";
    #   level = "release"; # info | release | warning | maintenance
    #   startsAt = "2026-12-20T08:00:00+08:00";
    #   endsAt = "2026-12-27T08:00:00+08:00";
    #   title = "支持 Office 文档在线预览";
    #   body = "点击工作区文件树中的 Office 文档即可预览。";
    # }
  ];

  # 登录页阻塞公告，启用示例：{ title = "维护通知"; body = "系统维护中，请稍后登录。"; }
  loginNotice = { };

  # Nix store 文件时间戳固定，同长度的更新不能依赖 Nginx 默认 ETag 判新。
  jsonLocation = name: value: {
    static.extraConfig = ''
      alias ${pkgs.writeText name (builtins.toJSON value)};
      types { }
      default_type "application/json; charset=utf-8";
      etag off;
      if_modified_since off;
      add_header Cache-Control "no-store" always;
    '';
  };
in
{
  nixos.services.nginx.https."aidesk.chn.moe".location = {
    "= /announcements.json" = jsonLocation "announcements.json" {
      version = 1;
      items = announcements;
    };
    "= /login-notice.json" = jsonLocation "login-notice.json" loginNotice;
    "= /version.json" = jsonLocation "version.json" {
      aideskRev = self.inputs.aidesk.shortRev or self.inputs.aidesk.rev or "unknown";
      nixosRev = self.shortRev or self.rev or "unknown";
    };
  };
}
