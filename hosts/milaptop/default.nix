{
  config,
  inputs,
  pkgs,
  ...
}:
{

  imports = [

    (inputs.nixos-hardware + "/common/cpu/intel")
    (inputs.nixos-hardware + "/common/gpu/intel/kaby-lake")

    ./hardware-configuration.nix
    ./sound.nix
  ];

  # Xiaomi Mi Notebook Pro 15.6 2018
  # CPU: Intel Core i7-8550U (Kaby Lake)
  # iGPU: UHD Graphics 620
  # dGPU: Nvidia MX150 (Pascal)

  networking.hostName = "milaptop";
  time.timeZone = "Europe/Podgorica";
  system.stateVersion = "24.11";

  hardware = {
    intelgpu.driver = "i915";
    enableRedistributableFirmware = true;
    nvidia = {
      open = false;
      package = config.boot.kernelPackages.nvidiaPackages.legacy_580;
      prime = {
        offload.enable = true;
        intelBusId = "PCI:0:2:0";
        nvidiaBusId = "PCI:1:0:0";
      };
    };
  };

  custom = {

    user-shell = "fish";

    desktop.niri = {
      enable = true;
      package = inputs.niri-git.packages.${pkgs.stdenv.hostPlatform.system}.niri;
    };

    hm-users = [
      "atimofeev"
      "alice"
    ];

    hardware = {
      bluetooth.enable = true;
      gpu-ordering = {
        enable = true;
        dgpu = "0x10de:0x1d12";
        igpu = "0x8086:0x5917";
      };
      nvidia.enable = true;
      peripherals = {
        zsa.enable = true;
      };
      power = {
        enable = true;
        ac-profile = "performance";
        dc-profile = "balanced";
        hibernate = true;
        usb-autosuspend-exclusions = [
          {
            # Lenovo Essential Wireless Keyboard and Mouse Combo
            productId = "60a9";
            vendorId = "17ef";
          }
          {
            # Microsoft Xbox One Wireless Adapter
            productId = "02e6";
            vendorId = "045e";
          }
          {
            # ZSA Voyager
            productId = "1977";
            vendorId = "3297";
          }
        ];
      };
      sound.enable = true;
      ssd.enable = true;
    };

    system = {
      automount.enable = true;
      boot = {
        enable = true;
        kernelPackages = pkgs.unstable.linuxPackages;
      };
      catppuccin = {
        enable = true;
        accent = "lavender";
        flavor = "mocha";
      };
      fonts.enable = true;
      lanzaboote.enable = true;
      locale = {
        enable = true;
        defaultLocale = "en_US.UTF-8";
        extraLocale = "en_GB.UTF-8";
      };
      logind.enable = true;
      network.enable = true;
      sops.enable = true;
    };

    applications = {
      chromium.enable = true;
      common-gui.enable = true;
      common-terminal.enable = true;
      games.enable = true;
    };

    services = {
      accounts-daemon.enable = true;
      dbus.enable = true;
      docker = {
        enable = true;
        package = pkgs.unstable.docker;
      };
      greetd.enable = true;
      homepage = {
        enable = true;
        background_image = inputs.walls + "/dark-shore.png";
      };
      kanata = {
        enable = true;
        devices = [ "/dev/input/by-path/platform-i8042-serio-0-event-kbd" ];
      };
      litellm = {
        enable = true;
        package = pkgs.unstable.litellm;
        environmentFile = config.sops.secrets."personal/env/coding-agents".path;
      };
      logrotate-nvim.enable = true;
      power-profiles-daemon.enable = true;
      printing.enable = true;
      scx.enable = true;
      searxng = {
        enable = true;
        port = 3000;
      };
      yubikey = {
        enable = true;
        yubikey-touch-detector = true;
      };
    };

    work = {
      ansible = {
        enable = true;
        package = pkgs.ansible_2_17;
      };
      cato = {
        enable = true;
        autoStart = false;
        # package = pkgs.unstable.cato-client;
      };
      globalprotect.enable = true;
      kube-tools.enable = true;
      misc-tools.enable = true;
      opentofu = {
        enable = true;
        package = pkgs.unstable.opentofu;
      };
      openvpn = {
        enable = true;
        autoStart = false;
      };
      wpa2-enterprise-fix.enable = true;
    };

  };

}
