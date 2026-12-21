{ pkgs, self, ... }:
let
  announcements = [
    {
      id = "2026-12-21-v0-4-2";
      level = "release";
      startsAt = "2026-12-21T10:35:00+08:00";
      endsAt = "2026-12-28T10:35:00+08:00";
      title = "v0.4.2更新";
      body = ''
        - 新增概念星图：可在登录页和新建会话空白页自由探索、查看词条，新建会话时还可一键「问问 AI」。
        - 重构新建会话与模型选择器：在同一窗口选择工作区和模型，直接在扁平列表的模型行内选择思考等级。智力、速度、费用均可通过下拉菜单切换指标并排序。
        - 可在会话设置中将已有会话移至其他工作区，运行中的会话可一键停止后再移动。
        - 优化了界面交互细节。
        - 修正了部分模型的上下文长度，GPT-6 系列统一为 105 万 Token；补充了长上下文分档计价，调整了 Gemini 的线路优先级。
      '';
    }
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
