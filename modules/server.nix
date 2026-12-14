{
  config,
  currentDomainName,
  ip,
  lib,
  ...
}:
let
  cfg = config.noaccOSModules.server;

  webPorts = [
    80
    443
  ];
  blockyPorts = [
    53
    4000
  ];
  allowedTCPPorts = webPorts ++ blockyPorts;
  allowedUDPPorts = webPorts ++ blockyPorts;
in
{
  options.noaccOSModules.server = {
    enable = lib.mkEnableOption "Configuration for a server device";
  };

  config = lib.mkIf cfg.enable {
    networking.firewall = {
      inherit allowedTCPPorts allowedUDPPorts;
    };

    services = {
      blocky = {
        enable = true;
        settings = {
          port = 53;
          httpPort = 4000;

          blocking.blackLists.ads = [ "https://raw.githubusercontent.com/StevenBlack/hosts/master/hosts" ];
          blocking.clientGroupsBlock.default = [ "ads" ];
          upstream.default = [
            "1.0.0.1"
            "1.1.1.1"
            "1.1.1.2"
            "1.0.0.2"
            "8.8.8.8"
            "8.8.4.4"
          ];
          customDNS.mapping = {
            ${currentDomainName} = ip;
          };
        };
      };

      caddy = {
        enable = true;
        # INFO so tls.obtain/renewal problems show up in the journal (default is ERROR)
        logFormat = lib.mkForce "level INFO";
      };

    };

    # Caddy's internal CA issues 12h certs; don't start it before the system
    # clock is set, or its monotonic renewal timer is computed from a wrong
    # (e.g. RTC-less built-in epoch) clock and the cert expires unsynced
    systemd.services.caddy = {
      after = [ "time-sync.target" ];
      wants = [ "time-sync.target" ];
    };

    noaccOSModules.docker.enable = true;
  };
}
