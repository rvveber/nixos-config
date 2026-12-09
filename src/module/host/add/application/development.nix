# Provides system-level Nix caches, project template registries, and services
# used by development environments.
{instant-development, ...}: {
  nix = {
    extraOptions = ''
      extra-substituters = https://devenv.cachix.org
      extra-trusted-public-keys = devenv.cachix.org-1:w1cLUi8dv3hnoSPGAuibQv+f9TZLr6cv/Hm9XgU50cw= nixpkgs-python.cachix.org-1:hxjI7pFxTyuTHn2NkvWCrAUcNZLNS3ZAvfYNuYifcEU=
    '';

    # Pin the project template flake in the system registry so
    # `nix flake init -t instant#<template>` resolves from /nix/store offline.
    registry.instant.flake = instant-development;
  };

  # Enable AT-SPI for accessibility tools like Orca
  services.gnome.at-spi2-core.enable = true;
}
