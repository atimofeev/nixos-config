{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.custom-hm.services.vicinae;
  launcher = config.custom-hm.user.launcher.app;
in
{

  options.custom-hm.services.vicinae = {
    enable = lib.mkEnableOption "vicinae bundle";
    package = lib.mkPackageOption pkgs "vicinae" { };
    command = lib.mkOption {
      default = "vicinae toggle";
      type = lib.types.str;
    };
    clipboard-cmd = lib.mkOption {
      default = "vicinae vicinae://launch/clipboard/history";
      type = lib.types.str;
    };
    web-search-cmd = lib.mkOption {
      default = "vicinae vicinae://launch/scripts/ddg-search.sh";
      type = lib.types.str;
    };
  };

  config = lib.mkIf (launcher == "vicinae" || cfg.enable) {

    xdg.dataFile."vicinae/scripts/ddg-search.sh" = {
      executable = true;
      text = ''
        #!/usr/bin/env bash

        # @raycast.schemaVersion 1
        # @raycast.title Search DDG
        # @raycast.mode silent
        # @raycast.icon 🦆

        query="$1"

        if [ -z "$query" ]; then
          # query=$(echo | vicinae dmenu -p "Search DDG: ")
          query=$(echo | vicinae dmenu -p "Search DDG: " -H 80 --no-footer)
        fi

        if [ -z "$query" ]; then
          exit 0
        fi

        selection=$(${pkgs.ddgr}/bin/ddgr --json -n 10 "$query" | \
          ${pkgs.jq}/bin/jq -r '.[] | "\(.title)  |  \(.url)"' | \
          vicinae dmenu -p "Select Result: ")

        if [ -n "$selection" ]; then
          url=$(echo "$selection" | awk '{print $NF}')

          # Escape the daemon's cgroup and launch in the user session
          ${pkgs.systemd}/bin/systemd-run --user --no-block ${pkgs.xdg-utils}/bin/xdg-open "$url"
        fi
      '';
    };

    programs.vicinae = {
      enable = true;
      inherit (cfg) package;
      systemd.enable = true;
      settings = {
        activate_on_single_click = true;
        close_on_focus_loss = true;
        favorites = [ "applications:zen-beta" ];
        font.normal = {
          family = "DejaVuSansM Nerd Font Mono";
          size = 11.5;
        };
        pop_to_root_on_close = true;
        providers = {
          application.preferences.defaultAction = "launch";
          developer.enabled = false;
          files.preferences.excludedIndexingPaths =
            lib.concatMap
              (
                home:
                map (path: "${home}/${path}") [
                  ".cargo/git"
                  ".cargo/registry"
                  ".kube/cache"
                  ".local/share/TelegramDesktop/tdata"
                  ".local/share/dsh/pnpm/store"
                  ".local/share/pnpm/store"
                  ".npm"
                  "go/pkg"
                ]
              )
              [
                config.home.homeDirectory
                # Built-in HOME-relative exclusions do not cover nested home copies.
                "${config.home.homeDirectory}/${config.home.username}"
              ];
          wm.enabled = false;
        };
        window = {
          csd = true;
          opacity = 1;
          rounding = 10;
        };
      };
      extensions = [
        pkgs.vicinae-bluetooth
        pkgs.vicinae-networkmanager-vpn
        pkgs.vicinae-wifi
        (config.lib.vicinae.mkRayCastExtension {
          name = "gif-search";
          sha256 = "sha256-aWIYh6tQbdZxT04TRVEc/HmgJUXFl0eMFpIZpCaIQ4U=";
          rev = "57a031113af4c6a35912a7e90e5937fb1aacc40b";
        })
        # NOTE: won't build
        # https://github.com/nix-community/home-manager/issues/8262
        # (config.lib.vicinae.mkRayCastExtension {
        #   name = "air-quality";
        #   sha256 = "sha256-vjMGvr/YP/FYfsL6LnICMXNuhbhNbzDtePka7pPCcXM=";
        #   rev = "fc54e0d0e82a3aaec0983dd4be128ce935acdbf0";
        # })
        # (config.lib.vicinae.mkRayCastExtension {
        #   name = "bitwarden";
        #   sha256 = "sha256-N1zAPZJmmfvSw425MQDopSm/stu1IRI2t17xo8Ml+8g=";
        #   rev = "b8c8fcd7ebd441a5452b396923f2a40e879565ba";
        # })
        # (config.lib.vicinae.mkRayCastExtension {
        #   name = "catppuccin";
        #   sha256 = "sha256-mR1jpp1PAVae2P5PB+cr4jbYF47EEtdj6koKRRnU7wo=";
        #   rev = "f8ee7250696ef4ba4b7f20804bb3ea99dff24aab";
        # })
        # (config.lib.vicinae.mkRayCastExtension {
        #   name = "duck-duck-go-search";
        #   sha256 = "sha256-bE/JiJxo2a2ZKo9fTj1Z3CCwbA9gUVSZYP8fjsHjBMA=";
        #   rev = "870667fc671801a467deb7c4c7fc72992efe3820";
        # })
        # (config.lib.vicinae.mkRayCastExtension {
        #   name = "weather";
        #   sha256 = "sha256-GopBV/7AiOTUYdz3anWcL2gd9dDg+6tgO4wckO4ATRs=";
        #   rev = "542ed079c2eb5a95df0835d83ab1f1c2b1970e44";
        # })
      ];

    };

  };

}
