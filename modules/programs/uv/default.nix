# my-dotfiles | Copyright (C) 2025 eth-p
# Repository: https://github.com/eth-p/my-dotfiles
#
# Program: https://github.com/ajeetdsouza/zoxide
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
    inPrompt = lib.mkEnableOption "show Python venv info in the shell prompt" // {
      default = true;
    };

    index = lib.mkOption {
      type = lib.types.listOf indexType;
      description = "List of PyPI indexes for uv to use.";
      default = [];
    };
  };

  config = mkIf cfg.enable (mkMerge [

    # Configure uv.
    {
      programs.uv = {
        enable = true;
        settings = lib.optionalAttrs (cfg.index != []) {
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

  ]);
}
