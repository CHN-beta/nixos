{
  config,
  lib,
  pkgs,
  ...
}:
let
  inherit (config.nixos.services.aidesk) users;
  subdomainOverrides = { };
  normalizeSubdomain =
    user:
    let
      replaced = lib.replaceStrings [ "_" ] [ "-" ] (lib.toLower user);
      matched = builtins.match "^-*([^-](.*[^-])?)-*$" replaced;
    in
    subdomainOverrides.${user} or (if matched == null then "" else builtins.head matched);
  userSubdomains = lib.genAttrs users normalizeSubdomain;
  listen8443 =
    map
      (addr: {
        inherit addr;
        port = 8443;
        ssl = true;
      })
      [
        "0.0.0.0"
        "[::]"
      ];
in
{
  assertions =
    (lib.mapAttrsToList (user: subdomain: {
      assertion = builtins.match "^[a-z0-9]([a-z0-9-]{0,61}[a-z0-9])?$" subdomain != null;
      message = "user-web: normalized subdomain '${subdomain}' for user '${user}' is not a valid RFC 1123 label";
    }) userSubdomains)
    ++ [
      {
        assertion =
          builtins.length (lib.unique (builtins.attrValues userSubdomains)) == builtins.length users;
        message = "user-web: duplicate normalized subdomains among aidesk users";
      }
    ];

  nixos = {
    services.acme.cert."aiweb.chn.moe" = {
      domains = [
        "aiweb.chn.moe"
        "*.aiweb.chn.moe"
      ];
      group = config.services.nginx.group;
    };
    packages.omp.userExtraSkillDirectories = lib.genAttrs users (
      user:
      let
        subdomain = userSubdomains.${user};
      in
      [
        (toString (
          pkgs.writeTextDir "aiweb/SKILL.md" ''
            ---
            name: aiweb
            description: 当用户需要部署、发布、托管或排查自己的静态网站或动态 Web 服务（https://${subdomain}.aiweb.chn.moe:8443）时使用。
            ---
            # 个人 Web 服务发布指南（`https://${subdomain}.aiweb.chn.moe:8443`）

            > **公网完全开放安全警告**：
            > 每次部署前与部署后，**必须**明确提醒用户：`https://${subdomain}.aiweb.chn.moe:8443` 对公网完全开放且**没有任何身份认证保护**，用户须自行承担安全风险。严禁暴露未鉴权的管理后台、敏感数据、内网代理、调试接口或任何密钥。

            ## 专属访问信息

            - **公网地址**：`https://${subdomain}.aiweb.chn.moe:8443`（后端生成绝对 URL、回调地址、CORS 或 CSRF 配置时须包含该域名与 `:8443` 端口）
            - **动态服务 UDS 路径**：`/run/aidesk-${user}/web.sock`
            - **静态文件目录**：`/var/lib/aiweb/${user}`（家目录快捷软链：`~/web`）

            ## Nginx 路由与回退规则

            - Nginx 已终结 TLS 并启用 HTTP/2，请求优先反向代理至 `/run/aidesk-${user}/web.sock`（已支持 WebSocket；如使用 SSE，请在响应头设置 `X-Accel-Buffering: no`）。
            - 仅当 UDS 未监听或不存在（连接返回 502）时，Nginx 才会回退到静态目录 `/var/lib/aiweb/${user}`；上游应用自身返回的 4xx/5xx 会原样透传给客户端。

            ## 动态服务部署规范（`systemd --user`）

            当前用户已启用 `linger`，且 `~/.config/systemd/user` 在系统重启后持久保留。将服务单元写入 `~/.config/systemd/user/<name>.service`：

            ```ini
            [Unit]
            Description=My Web App
            After=network.target

            [Service]
            Type=simple
            WorkingDirectory=/home/${user}/<project>
            Environment=PATH=/home/${user}/<project>/.nix-gc-root/bin:/run/current-system/sw/bin
            UMask=0007
            ExecStartPre=-/run/current-system/sw/bin/rm -f /run/aidesk-${user}/web.sock
            ExecStart=/home/${user}/<project>/.nix-gc-root/bin/<cmd>
            ExecStopPost=-/run/current-system/sw/bin/rm -f /run/aidesk-${user}/web.sock
            Restart=on-failure
            RestartSec=3

            [Install]
            WantedBy=default.target
            ```

            常用管理命令：
            ```bash
            systemctl --user daemon-reload
            systemctl --user enable --now <name>.service
            systemctl --user status <name>.service
            journalctl --user -u <name>.service -n 50 --no-pager
            ```

            常见框架监听 UDS 示例：
            - **Node.js / Bun**：`server.listen("/run/aidesk-${user}/web.sock")` / `Bun.serve({ unix: "/run/aidesk-${user}/web.sock", fetch })`
            - **Python (uvicorn)**：`uvicorn app:app --uds /run/aidesk-${user}/web.sock`
            - **Go**：`net.Listen("unix", "/run/aidesk-${user}/web.sock")`

            ## 静态部署规范

            - 直接将构建产物写入 `/var/lib/aiweb/${user}`（或 `~/web`）。
            - **严禁**在静态目录内放置指向 `/var/lib/aiweb/${user}` 之外的符号链接（Nginx 已启用 `disable_symlinks`）。
            - 若因编辑器/构建工具生成 `0600` 文件导致 403，执行：
              ```bash
              chmod -R g+rX /var/lib/aiweb/${user}
              ```
            - 从动态服务切回静态站点时，只需停止对应的 `systemd --user` 服务（`ExecStopPost` 会自动删除 socket）。

            ## Nix `symlinkJoin` GC Root 标准用法

            严禁手动 `ln -s /nix/store/...`（不会被 Nix GC 识别）。使用系统内置 flake registry 构建并注册 GC Root：

            ```bash
            nix build --impure --expr '
              let pkgs = import (builtins.getFlake "nixpkgs") {};
              in pkgs.symlinkJoin {
                name = "web-env";
                paths = with pkgs; [
                  nodejs_22
                  (python3.withPackages (ps: with ps; [ fastapi uvicorn ]))
                ];
              }
            ' -o /home/${user}/<project>/.nix-gc-root
            ```

            - Python 第三方库必须通过 `python3.withPackages` 打包。
            - 依赖变更时重新运行上述 `nix build -o ...` 即可原子更新 `.nix-gc-root`，随后重启用户服务。
            - 项目下线时直接删除 `.nix-gc-root` 即可由 Nix GC 自动回收。

            ## 排障速查

            ```bash
            # 1. 检查 UDS 权限（应为 srwxrwx--- ${user} nginx）
            ls -la /run/aidesk-${user}/web.sock

            # 2. 绕过 Nginx 直连本地 UDS 验证后端响应
            curl --unix-socket /run/aidesk-${user}/web.sock http://localhost/

            # 3. 验证公网 HTTPS 访问
            curl -I https://${subdomain}.aiweb.chn.moe:8443
            ```
          ''
        ))
      ]
    );
  };

  systemd.tmpfiles.rules = [
    "d /var/lib/aiweb 0755 root root -"
  ]
  ++ lib.concatMap (user: [
    "d /run/aidesk-${user} 2750 ${user} nginx -"
    "d /var/lib/aiweb/${user} 2750 ${user} nginx -"
    "a+ /var/lib/aiweb/${user} - - - - d:g:nginx:rX,g:nginx:rX"
  ]) users;

  home-manager.users = lib.genAttrs users (
    user: homeInputs: {
      config.home.file."web".source =
        homeInputs.config.lib.file.mkOutOfStoreSymlink "/var/lib/aiweb/${user}";
    }
  );

  services.nginx.virtualHosts = {
    "https-8443-default" = {
      default = true;
      rejectSSL = true;
      listen = listen8443;
    };
  }
  // lib.genAttrs' users (
    user:
    lib.nameValuePair "user-web:${user}" {
      serverName = "${userSubdomains.${user}}.aiweb.chn.moe";
      onlySSL = true;
      useACMEHost = "aiweb.chn.moe";
      http2 = true;
      listen = listen8443;
      locations = {
        "/" = {
          proxyPass = "http://unix:/run/aidesk-${user}/web.sock:";
          proxyWebsockets = true;
          extraConfig = ''
            proxy_set_header Host $host:$server_port;
            proxy_intercept_errors off;
            proxy_connect_timeout 2s;
            error_page 502 = @static;
            recursive_error_pages on;
          '';
        };
        "@static" = {
          root = "/var/lib/aiweb/${user}";
          extraConfig = ''
            disable_symlinks on from=/var/lib/aiweb/${user};
            index index.html index.htm;
            try_files $uri $uri/ =404;
          '';
        };
      };
    }
  );
}
