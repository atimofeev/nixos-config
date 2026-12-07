{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.custom.services.greetd;
in
{

  options.custom.services.greetd = {
    enable = lib.mkEnableOption "greetd bundle";
  };

  config = lib.mkIf cfg.enable {
    services.greetd = {
      enable = true;
      useTextGreeter = true;
      settings = {
        default_session = {
          # Keep shell quoting out of TOML: greetd cannot parse triple-quoted strings.
          command = pkgs.writeShellScript "greetd-tuigreet" (
            "exec "
            + lib.escapeShellArgs [
              (lib.getExe pkgs.tuigreet)
              "--asterisks"
              "--remember"
              "--remember-user-session"
              "--sessions"
              "/run/current-system/sw/share/wayland-sessions"
              "--greeting"
              "Hey you. You're finally awake."
            ]
          );
          user = "greeter";
        };
      };
    };
  };

}
