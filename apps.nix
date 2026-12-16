self:
let
  inherit (self.packages.x86_64-linux) pkgs lib;
  build =
    self.nixosConfigurations
    |> lib.attrValues
    |> lib.map (s: lib.unsafeDiscardStringContext s.config.system.build.toplevel.drvPath)
    |> (
      list:
      [
        "nix-build-plus"
        "--big-parallel-cores"
        "16"
        "--default-cores"
        "4"
      ]
      ++ list
    )
    |> lib.concatStringsSep " "
    |> pkgs.writeShellScript "build";

  deploy =
    let
      doNotDeploy = [ "pe" ];
      doNotUseTailscale = [
        "vps4"
        "vps6"
        "vps10"
      ];
      deployKdl =
        self.nixosConfigurations
        |> lib.attrNames
        |> lib.subtractLists doNotDeploy
        |> lib.map (
          host:
          let
            connect = if lib.elem host doNotUseTailscale then host else "ts.${host}";
          in
          ''
            tab name="${host}" {
              pane command="nixos-rebuild" {
                args "switch" "--flake" ".#${host}" "--target-host" "root@${connect}"
              }
            }
          ''
        )
        |> (
          hosts:
          pkgs.writeText "deploy.kdl" ''
            layout {
              default_tab_template {
                pane size=1 borderless=true {
                  plugin location="zellij:tab-bar"
                }
                children
                pane size=2 borderless=true {
                  plugin location="zellij:status-bar"
                }
              }
              ${lib.concatStringsSep "\n" hosts}
            }
          ''
        );
    in
    pkgs.writeShellScript "deploy" "zellij --layout ${deployKdl}";

  push-cache = pkgs.writeShellScript "push-cache" ''
    sqlite3 /nix/var/nix/db/db.sqlite \
      "SELECT path FROM ValidPaths WHERE id NOT IN (SELECT reference FROM Refs WHERE referrer != reference);" \
      | xargs -r -d '\n' -n 10 niks3 push \
          --server-url https://nixcache.chn.moe \
          --auth-token-path /run/secrets/niks3/token \
          "$@"
  '';
in
{
  inherit (self.packages.x86_64-linux) dns-push;
  inherit build deploy push-cache;
}
|> builtins.mapAttrs (
  _: v: {
    type = "app";
    program = "${v}";
    drv = v;
  }
)
