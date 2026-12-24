{ inputs, ... }:
{

  nixpkgs.overlays = [
    (import ./unstable.nix { inherit inputs; })
    (import ./ansible_2_17.nix) # NOTE: reached EOL
    (import ./dux-shell.nix { inherit inputs; })
    (import ./firefoxpwa.nix) # NOTE: pin 2.18.0, 2.18.2 build bug
    (import ./kubie.nix) # BUG: https://github.com/kubie-org/kubie/issues/444
    (import ./networkmanager-gpclient.nix)
    (import ./spotify-player.nix) # NOTE: required for wayland-pipewire-idle-inhibit
    (import ./starship-jj.nix) # NOTE: use unreleased hex color support
  ];

}
