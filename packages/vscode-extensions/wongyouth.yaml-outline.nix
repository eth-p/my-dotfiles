# my-dotfiles | Copyright (C) 2026 eth-p
# Repository: https://github.com/eth-p/my-dotfiles
#
# Program: https://code.visualstudio.com/
# Extension: https://marketplace.visualstudio.com/items?itemName=wongyouth.yaml-outline
# ==============================================================================
{
  lib,
  vscode-utils,
}:
vscode-utils.buildVscodeMarketplaceExtension {
  mktplcRef = {
    name = "yaml-outline";
    publisher = "wongyouth";
    version = "0.3.3";
    hash = "sha256-Id/nix1PwZDrg6URrqC3dYCiIQc95fbMdNBmSkV3U5Y=";
  };
  meta = {
    changelog = "https://marketplace.visualstudio.com/items/wongyouth.yaml-outline/changelog";
    description = "Provides an outline view for YAML files in Visual Studio Code.";
    downloadPage = "https://marketplace.visualstudio.com/items?itemName=wongyouth.yaml-outline";
    homepage = "https://github.com/wongyouth/vscode-yaml-outline";
    license = lib.licenses.mit;
    maintainers = [ ];
  };
}
