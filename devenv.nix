{
  pkgs,
  lib,
  config,
  ...
}:
{
  languages.elixir.enable = true;

  packages = [
    pkgs.git
    pkgs.expect
  ]
  ++ lib.optionals pkgs.stdenv.isLinux [ pkgs.inotify-tools ];
  git-hooks.hooks = {
    mix-format.enable = true;
  };
}
