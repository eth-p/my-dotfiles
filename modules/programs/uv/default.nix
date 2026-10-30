# my-dotfiles | Copyright (C) 2026 eth-p
# Repository: https://github.com/eth-p/my-dotfiles
#
# Program: https://docs.astral.sh/uv/
# ==============================================================================
{
  lib,
  config,
  my-dotfiles,
  pkgs,
  ...
}:
let
  inherit (lib) mkIf mkMerge;
  cfg = config.my-dotfiles.programs.uv;
  cfgGlobal = config.my-dotfiles.global;
  nerdOr = my-dotfiles.lib.text.nerdOr cfgGlobal.nerdfonts;

  indexType = lib.types.submodule {
    options = {
      name = lib.mkOption {
        type = lib.types.str;
        description = "Name of the PyPI index.";
      };
      url = lib.mkOption {
        type = lib.types.str;
        description = "The index URL.";
      };
    };
  };
in
{
  options.my-dotfiles.programs.uv = {
    enable = lib.mkEnableOption "install and configure uv";

    package = lib.mkOption {
      type = lib.types.package;
      description = "The uv nix package.";
      default = pkgs.uv;
    };

    environmentVariables = lib.mkOption {
      type = lib.types.attrsOf lib.types.str;
      description = "Environment variables added to uv executables.";
      default = { };
    };

    inPrompt = lib.mkEnableOption "show Python venv info in the shell prompt" // {
      default = true;
    };

    network.timeout = lib.mkOption {
      type = lib.types.nullOr lib.types.int;
      description = "Network timeout for uv in seconds.";
      default = null;
    };

    index = lib.mkOption {
      type = lib.types.listOf indexType;
      description = "List of PyPI indexes for uv to use.";
      default = [ ];
    };
  };

  config =
    let
      finalEnvironmentVariables =
        cfg.environmentVariables
        // lib.optionalAttrs (cfg.network.timeout != null) {
          UV_HTTP_TIMEOUT = toString cfg.network.timeout;
        };

    in
    mkMerge [
      {
        assertions = [
          {
            assertion =
              cfg.network.timeout == null || !(builtins.hasAttr "UV_HTTP_TIMEOUT" cfg.environmentVariables);
            message = "UV_HTTP_TIMEOUT must not be specified in environmentVariables when my-dotfiles.programs.uv.network.timeout is set.";
          }
        ];
      }
      (mkIf cfg.enable (mkMerge [

        # Configure uv.
        {
          programs.uv = {
            enable = true;

            package =
              if cfg.environmentVariables == { } then
                cfg.package
              else
                pkgs.callPackage ./uv-wrapped.nix {
                  uv = cfg.package;
                  environmentVariables = finalEnvironmentVariables;
                };

            settings = lib.optionalAttrs (cfg.index != [ ]) {
              index = cfg.index;
            };
          };
        }

        # Configure oh-my-posh to show Python venv info.
        (mkIf cfg.inPrompt {
          my-dotfiles.programs.oh-my-posh.envAnnotations.venv = {
            priority = 0;
            type = "python";

            foreground = "p:envs_fg_venv";
            background = "p:envs_bg";

            style = "diamond";
            leading_diamond = " ";
            trailing_diamond = "";

            display_mode = "environment"; # Only show within a venv.
            display_default = false;
            fetch_virtual_env = false;
            cache_duration = "30s";
            tooling = [ "uv" ];

            template = (
              builtins.concatStringsSep "" [
                (
                  # EC39
                  nerdOr " " "Py "
                )
                "{{ .Major }}.{{ .Minor }}"
              ]
            );
          };
        })

      ]))
    ];
}
