{
  config,
  inputs,
  pkgs,
  ...
}:
{

  imports = [

    ./neovim

    # ./gnome
    # ./hyprland
    ./niri

    ./shell-aliases.nix
    ./xdg-mime.nix

  ];

  custom-hm = {

    user = {
      terminal = "kitty";
      editor = "nix run ${config.home.homeDirectory}/repos/nixvim-config --";
      launcher.app = "vicinae";
      input = {
        repeat-delay = 275;
        repeat-rate = 35;
        mouse-sensitivity = -0.8;
        touchpad-sensitivity = -0.15;
        xkb = {
          layout = "us,ru";
          options = "grp:win_space_toggle";
        };
      };
      wallpaper.source = inputs.walls;
    };

    applications = {
      atuin = {
        enable = true;
        package = pkgs.unstable.atuin;
        sync = {
          enable = true;
          address = "https://atuin.prosto.dev";
        };
      };
      bash.enable = true;
      bat.enable = true;
      btop.enable = true;
      carapace.enable = true;
      direnv.enable = true;
      dsh = {
        enable = true;
        package = inputs.llm-agents.packages.${pkgs.stdenv.hostPlatform.system}.dsh;
      };
      eza.enable = true;
      firefox.enable = true;
      fish.enable = true;
      git.enable = true;
      herdr = {
        enable = true;
        # package = inputs.llm-agents.packages.${pkgs.stdenv.hostPlatform.system}.herdr;
        package = pkgs.herdr;
      };
      htop = {
        enable = true;
        package = pkgs.htop-vim;
      };
      imv.enable = true;
      jujutsu.enable = true;
      k9s = {
        enable = true;
        package = pkgs.unstable.k9s;
      };
      mcp.enable = true;
      mpv.enable = true;
      nushell.enable = true;
      obsidian = {
        enable = true;
        package = pkgs.unstable.obsidian;
      };
      opencode.enable = true;
      pi-coding-agent = {
        enable = true;
        package = inputs.llm-agents.packages.${pkgs.stdenv.hostPlatform.system}.pi;
      };
      qbittorrent.enable = true;
      ripgrep.enable = true;
      rofi.enable = true;
      rog-control-center = {
        enable = true;
        package = pkgs.unstable.asusctl;
      };
      spotify-player = {
        enable = true;
        package = pkgs.unstable.spotify-player;
      };
      ssh = {
        enable = true;
        agent = true;
        ssh-add-on-boot = true;
      };
      starship.enable = true;
      swappy.enable = true;
      tealdeer.enable = true;
      vcv-rack.enable = true;
      yazi.enable = true;
      zathura.enable = true;
      zen-browser.enable = true;
      zoxide.enable = true;
    };

    services = {
      cliphist.enable = true;
      dux-calendar.enable = true;
      dux-shell.enable = true;
      hypridle.enable = false;
      hyprpanel.enable = false;
      hyprpaper.enable = false;
      hyprsunset.enable = false;
      polkit-gnome.enable = true;
      syncthing.enable = true;
      vicinae = {
        enable = true;
        package = pkgs.unstable.vicinae;
      };
    };

    system = {
      nix-index.enable = true;
    };

  };

}
