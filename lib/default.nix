self:
let
  __functor = final: prev: rec {
    inherit __functor;
    mkConditional =
      condition: trueResult: falseResult:
      final.mkMerge [
        (final.mkIf condition trueResult)
        (final.mkIf (!condition) falseResult)
      ];

    # Behaviors of these two NixOS modules would be different:
    # { pkgs, ... }@inputs: { environment.systemPackages = [ pkgs.hello ]; }
    # inputs: { environment.systemPackages = [ pkgs.hello ]; }
    # The second one would failed to evaluate because nixpkgs would not pass pkgs to it.
    # So that we wrote a wrapper to make it always works like the first one.
    mkModules =
      moduleList:
      (builtins.map (
        let
          handle =
            module:
            let
              type = builtins.typeOf module;
            in
            if type == "path" || type == "string" then
              (handle (import module))
            else if type == "lambda" && builtins.functionArgs module == { } then
              ({ pkgs, utils, ... }@inputs: (module inputs))
            else
              module;
        in
        handle
      ) moduleList);

    # return a list of path, including:
    # - all .nix file in the directory except for default.nix
    # - all directories containing a default.nix
    findModules =
      path:
      mkModules (
        builtins.filter (path: path != null) (
          builtins.map (
            subPath:
            if subPath.value == "regular" && subPath.name != "default.nix" then
              if final.strings.hasSuffix ".nix" subPath.name then "${path}/${subPath.name}" else null
            else if subPath.value == "directory" then
              if (builtins.readDir "${path}/${subPath.name}")."default.nix" or null == "regular" then
                "${path}/${subPath.name}"
              else
                null
            else
              null
          ) (final.attrsToList (builtins.readDir path))
        )
      );

    buildNixpkgsConfig = import ./buildNixpkgsConfig final self;
  };
in
self.inputs.nixpkgs.lib.extend __functor
