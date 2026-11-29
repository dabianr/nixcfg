{
  pkgs,
  username,
  lib,
  config,
  ...
}: let
  cfg = config.apps.toolkits.misc;
in {
  options.apps.toolkits.misc.enable = lib.mkEnableOption "misc desktop apps";

  config = lib.mkIf cfg.enable {
    # locosend
    networking.firewall = {
      allowedTCPPorts = [53317];
      allowedUDPPorts = [53317];
    };

    home-manager.users.${username} = {
      home.packages = with pkgs; [
        # ── editor ────────────────────────────────────
        # zathura
        # gimp
        imhex
        # libreoffice-qt
        # kdePackages.calligra
        # onlyoffice-desktopeditors
        obsidian
        # ocamlPackages.cpdf
        # krita
        # blender
        # ── stream ────────────────────────────────────
        # 不要浏览器源, 省掉 cef (0.4G)
        (obs-studio.override {browserSupport = false;})
        # showmethekey
        vlc

        # ── apps ──────────────────────────────────────
        # bottles
        gearlever
        localsend
        # pomodoro-gtk
        # keepassxc

        # ── 某些功能 ──────────────────────────────────
        btop
        kdePackages.filelight
        xfce4-taskmanager

        # ── xjb ───────────────────────────────────────
        # fastfetch
        jq
        openssl
        xeyes

        # ── misc ───────────────────────────────────
        bubblewrap
        mariadb.client
      ];
    };
  };
}
