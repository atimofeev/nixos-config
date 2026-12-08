{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.custom.services.homepage;
  homepagePackage = config.services.homepage-dashboard.package;
  backgroundImages = pkgs.runCommand "homepage-images" { } ''
    cp -r --no-preserve=mode ${homepagePackage}/share/homepage/public/images "$out"
    ln -s ${cfg.background_image} "$out/${builtins.baseNameOf cfg.background_image}"
  '';
in
{

  imports = [
    ./bookmarks.nix
    ./integrations.nix
    ./widgets.nix
  ];

  options.custom.services.homepage = {
    enable = lib.mkEnableOption "homepage bundle";
    background_image = lib.mkOption {
      default = null;
      type = lib.types.nullOr lib.types.path;
    };
    listenPort = lib.mkOption {
      default = 8888;
      type = lib.types.int;
    };
  };

  config = lib.mkIf cfg.enable {

    services.homepage-dashboard = {
      enable = true;
      inherit (cfg) listenPort;

      # Surfingkeys otherwise mounts hints in the hidden Quick Launch dialog.
      customCSS = ''
        [role="dialog"][aria-hidden="true"] dialog {
          display: none;
        }
      '';

      settings = {
        title = "${config.custom.hm-admin} dashboard";
        cardBlur = "sm";
        color = "slate";
        hideVersion = true;
        target = "_self";
        theme = "dark";
      }
      // lib.optionalAttrs (cfg.background_image != null) {
        background = {
          image = "images/${builtins.baseNameOf cfg.background_image}";
          # blur = "sm";
          saturate = 50;
          brightness = 85;
          opacity = 50;
        };
      };
    };

    # Serve local images inside the service namespace without rebuilding the app.
    systemd.services.homepage-dashboard.serviceConfig.BindReadOnlyPaths =
      lib.mkIf (cfg.background_image != null) [
        "${backgroundImages}:${homepagePackage}/share/homepage/public/images"
      ];
  };

}
