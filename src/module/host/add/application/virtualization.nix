# Enables libvirt and installs QEMU for local virtual machines.
{pkgs, ...}: {
  virtualisation.libvirtd = {
    enable = true;
    onBoot = "ignore";
    onShutdown = "shutdown";
    allowedBridges = [];
  };

  environment.systemPackages = with pkgs; [
    qemu
  ];
}
