{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.custom-hm.applications.kitty;
  inherit (config.custom-hm.user) terminal;
in
{

  options.custom-hm.applications.kitty = {
    enable = lib.mkEnableOption "kitty bundle";
  };

  config = lib.mkIf (terminal == "kitty" || cfg.enable) {
    programs.kitty = {
      enable = true;

      mouseBindings."left click grabbed" = "mouse_handle_click link";

      shellIntegration = {
        enableBashIntegration = config.programs.bash.enable;
        enableFishIntegration = config.programs.fish.enable;
        enableZshIntegration = config.programs.zsh.enable;
      };

      settings = {
        # Font
        font_size = 12;
        font_family = "DejaVuSansM Nerd Font Mono";
        bold_font = "auto";
        italic_font = "auto";
        bold_italic_font = "auto";

        # gotta go fast!
        repaint_delay = 8; # 150 FPS
        input_delay = 0; # Remove artificial input delay
        sync_to_monitor = "no"; # turn off vsync

        # tabs
        tab_bar_style = "powerline";
        tab_powerline_style = "slanted";

        # Window
        # background_opacity = "0.8";
        hide_window_decorations = "yes";
        confirm_os_window_close = "2";
        window_border_width = "1.5pt";

        copy_on_select = "yes";
        cursor_trail = 3;
        enable_audio_bell = "no";
        focus_follows_mouse = "yes";
        strip_trailing_spaces = "smart";

        # Fix issues related to SSH (may break kitty functionality):
        term = "xterm-256color";

        scrollback_lines = "20000";
      };

      keybindings = {
        "ctrl+backspace" = "send_text all \\x17";
        "ctrl+delete" = "send_text all \\ed";
        "ctrl+v" = "paste_from_clipboard";
        "ctrl+shift+left" = "none"; # conflicts with nvim KBs
        "ctrl+shift+right" = "none";
      };

    };

    # Tricks GLib into using Kitty by pretending to be xterm
    home.packages = [
      (pkgs.writeShellScriptBin "xterm" ''
        exec ${pkgs.kitty}/bin/kitty "$@"
      '')
    ];

    # Keep kitty-open out of terminal pickers
    xdg.dataFile."applications/kitty-open.desktop".source = pkgs.runCommand "kitty-open.desktop" { } ''
      substitute ${config.programs.kitty.package}/share/applications/kitty-open.desktop "$out" \
        --replace-fail "Categories=System;TerminalEmulator;" "Categories=System;"
    '';

    xdg.configFile."kitty/diff.conf" =
      let
        themeSource =
          pkgs.fetchFromGitHub {
            owner = "catppuccin";
            repo = "kitty";
            rev = "4820b3ef3f4968cf3084b2239ce7d1e99ea04dda";
            sha256 = "sha256-uZSx+fuzcW//5/FtW98q7G4xRRjJjD5aQMbvJ4cs94U=";
          }
          + "/themes/diff-macchiato.conf";
      in
      {
        source = themeSource;
      };

  };
}
