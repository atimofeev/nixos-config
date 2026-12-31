_: prev:
let
  xoneOverlay = _: kprev: {
    xone = kprev.xone.overrideAttrs (old: {
      # Upstream normally fills in MODULE_VERSION in install.sh.
      postPatch = (old.postPatch or "") + ''
        substituteInPlace */*.c --replace-quiet '#VERSION#' "$version"
      '';
      src = old.src.override {
        hash = "sha256-rBGXDXx3PkuN+qSsl/oWJrqsdaUtoxowxe4OB6w3hFw=";
      };
      version = "0.6.2";
    });
  };
in
{
  linuxPackages = prev.linuxPackages.extend xoneOverlay;
  linuxPackages_latest = prev.linuxPackages_latest.extend xoneOverlay;
}
