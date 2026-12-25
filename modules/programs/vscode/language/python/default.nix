# my-dotfiles | Copyright (C) 2025-2026 eth-p
# Repository: https://github.com/eth-p/my-dotfiles
#
# Program: https://code.visualstudio.com/
# ==============================================================================
{
  lib,
  pkgs,
  config,
  my-dotfiles,
  ...
}:
let
  inherit (lib) mkIf mkMerge;
  inherit (my-dotfiles.lib.programs) vscode;
  extensions = pkgs.vscode-extensions;
  vscodeCfg = vscode.getConfig config;
  cfg = vscodeCfg.language.python;
in
{
  options.my-dotfiles.programs.vscode.language.python = {
    enable = lib.mkEnableOption "add python language support to Visual Studio Code";
  };

  config = mkIf (vscodeCfg.enable && cfg.enable) (mkMerge [

    {
      programs.vscode = {
        profiles.default.extensions = with extensions; [
          # Install the Python extension.
          # https://marketplace.visualstudio.com/items?itemName=ms-python.python
          ms-python.python

          # Install the Pylance extension (required by the Python extension).
          # https://marketplace.visualstudio.com/items?itemName=ms-python.vscode-pylance
          ms-python.vscode-pylance

          # Install the Python Environments extension.
          # https://marketplace.visualstudio.com/items?itemName=ms-python.vscode-python-envs
          ms-python.vscode-python-envs

          # Install the Ruff extension.
          charliermarsh.ruff

          # Install the autoDocstring extension.
          # https://marketplace.visualstudio.com/items?itemName=njpwerner.autodocstring
          njpwerner.autodocstring
        ];

        # Configure Python type checking.
        profiles.default.userSettings = {
          "python.analysis.typeCheckingMode" = "basic";
        };
      };

      nixpkgs.config.allowUnfreePackages = [
        "vscode-extension-MS-python-vscode-pylance"
      ];
    }

  ]);
}
