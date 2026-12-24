_: prev:
let
  xoneOverlay = _: kprev: {
    xone = kprev.xone.overrideAttrs (old: {
      # Upstream normally fills in MODULE_VERSION in install.sh.
      postPatch = (old.postPatch or "") + ''
        substituteInPlace */*.c --replace-quiet '#VERSION#' "$version"
      '';
      src = old.src.override {
        hash = "sha256-arvxHaUL+yWB49eBUOlB4JUhpAFCTSdx5QsLqLl7VkY=";
      };
      version = "0.6.0";
    });
  };
in
{
  linuxPackages = prev.linuxPackages.extend xoneOverlay;
  linuxPackages_latest = prev.linuxPackages_latest.extend xoneOverlay;
}
