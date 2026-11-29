{ config, ... }:
{
  services.i2pd = {
    enable = true;
    settings = {
      httpproxy.enabled = true;
      http.enabled = true;
    };
    clientTunnels = {
      "IRC" = {
        destination = "irc.echelon.i2p";
        destinationport = 6667;
        address = "127.0.0.1";
        port = 6668;
      };
    };
  };
}
