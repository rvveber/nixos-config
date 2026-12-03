# Enables mDNS service discovery and opens its required firewall ports.
{
  services.avahi = {
    enable = true;
    nssmdns4 = true;
    nssmdns6 = true;
    openFirewall = true;
    publish = {
      enable = false;
      userServices = false;
    };
  };
}
