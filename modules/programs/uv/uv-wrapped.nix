# my-dotfiles | Copyright (C) 2026 eth-p
# Repository: https://github.com/eth-p/my-dotfiles
#
# Creates a wrapped uv package that injects environment variables.
# ==============================================================================
{
  lib,
  uv,

  symlinkJoin,
  makeBinaryWrapper,

  # Options:
  environmentVariables ? { },
}:
symlinkJoin {
  pname = "uv-wrapped";
  inherit (uv) version meta;

  paths = [ uv ];
  nativeBuildInputs = [ makeBinaryWrapper ];

  postBuild = lib.optionalString (environmentVariables != { }) ''
    for file in "$out"/bin/*; do
      if [ -x "$file" ]; then
        wrapProgram "$file" \
          ${lib.concatMapAttrsStringSep " " (
            var: value: "--set-default ${lib.escapeShellArg var} ${lib.escapeShellArg value}"
          ) environmentVariables}
      fi
    done
  '';

  passthru = (uv.passthru or { }) // {
    unwrapped = uv;
  };
}
