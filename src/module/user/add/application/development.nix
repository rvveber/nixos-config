# Installs per-user source-control and reproducible development tooling.
{pkgs, ...}: {
  programs.direnv.enable = true;

  programs.git = {
    enable = true;
    lfs.enable = true;
  };

  home.packages = with pkgs; [
    gnumake
    cachix
    devenv
    koji # cli tool for conventional commits
    git-absorb # quickly integrate small changes back into their commits (github.com/tummychow/git-absorb)
    nerd-fonts.symbols-only
    bruno # rest client
    httptoolkit # read traffic of applications
  ];
}
