# my-dotfiles | Copyright (C) 2025 eth-p
# Repository: https://github.com/eth-p/my-dotfiles
#
# Program: https://devenv.sh/
# ==============================================================================
{
  lib,
  config,
  pkgs,
  my-dotfiles,
  ...
}@inputs:
let
  inherit (lib) mkIf mkMerge;
  cfg = config.my-dotfiles.programs.devenv;
  cfgGlobal = config.my-dotfiles.global;
  nerdOr = my-dotfiles.lib.text.nerdOr cfgGlobal.nerdfonts;
in
{
  options.my-dotfiles.programs.devenv = {
    enable = lib.mkEnableOption "install devenv";
    enableShellIntegration = lib.mkEnableOption "enable shell integration for devenv";
    inPrompt = lib.mkEnableOption "show git info in the shell prompt";
  };

  config = mkIf cfg.enable (mkMerge [

    # Enable devenv.
    {
      programs.devenv.enable = true;
    }

    # Configure oh-my-posh to show devenv info.
    (mkIf cfg.inPrompt {
      my-dotfiles.programs.oh-my-posh.envAnnotations.devenv = {
        priority = 0;
        type = "text";

        foreground = "p:envs_fg_devenv";
        background = "p:envs_bg";

        style = "diamond";
        leading_diamond = " ";
        trailing_diamond = "";

        template = (
          builtins.concatStringsSep "" [
            "{{ if .Env.DEVENV_ROOT }}"
            (
              # F1064
              nerdOr "󱁤 " "devenv"
            )
            "{{ end }}"
          ]
        );
      };
    })

    # Configure shell integration.
    (mkIf cfg.enableShellIntegration {
      programs.devenv.enableFishIntegration = true;
    })

  ]);
}
