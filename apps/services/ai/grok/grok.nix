{
  config,
  lib,
  pkgs,
  username,
  ...
}: let
  cfg = config.apps.services.ai.grok;
  grokWrapped = import ../wrap.nix {inherit config pkgs;} "grok" pkgs.grok-build "grok";
in {
  options.apps.services.ai.grok.enable = lib.mkEnableOption "grok-build (xAI coding agent) CLI";

  config = lib.mkIf cfg.enable {
    environment.systemPackages = [
      grokWrapped
    ];

    home-manager.users.${username} = {
      home.activation.seedGrokConfig = ''
        if [ ! -f "$HOME/.grok/config.toml" ]; then
          mkdir -p "$HOME/.grok"
          install -m 644 ${./config.toml} "$HOME/.grok/config.toml"
        fi
      '';
    };
  };
}
