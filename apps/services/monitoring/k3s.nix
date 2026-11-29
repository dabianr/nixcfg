{
  config,
  lib,
  username,
  ...
}: let
  cfg = config.apps.services.monitoring.k3s;
in {
  options.apps.services.monitoring.k3s.enable = lib.mkEnableOption "single-node k3s server";

  config = lib.mkIf cfg.enable {
    users.groups.k3s = {};
    users.users.${username}.extraGroups = ["k3s"];

    services.k3s = {
      enable = true;
      role = "server";
      extraFlags = [
        "--write-kubeconfig-mode=640"
        "--write-kubeconfig-group=k3s"
      ];
    };

    systemd.services.k3s = {
      wantedBy = lib.mkForce [];
      wants = lib.mkForce ["firewall.service"];
      after = lib.mkForce ["firewall.service" "network.target"];

      serviceConfig = {
        TimeoutStartSec = lib.mkForce "10min";
        TimeoutStopSec = lib.mkForce "15s";
        KillMode = lib.mkForce "mixed";
      };
    };
    systemd.timers.k3s = {
      wantedBy = ["timers.target"];
      timerConfig.OnBootSec = "2min";
    };

    # /proc/net -> /proc/self/net, 所以 node-exporter 是 hostNetwork
    networking.firewall = {
      allowedTCPPorts = [6443 10250];
      allowedUDPPorts = [8472];
      extraInputRules = ''
        iifname "cni0" tcp dport 9100 accept
      '';
    };
  };
}
