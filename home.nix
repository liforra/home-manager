{ lib, pkgs, ... }:
{
  home = {
    packages = with pkgs; [
      hello
      zsh
      git
    ];

    username = "liforra";
    homeDirectory = "/home/liforra";

    stateVersion = "23.11";
  };
}
