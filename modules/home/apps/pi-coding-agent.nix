{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.custom-hm.applications.pi-coding-agent;

  envFile = config.sops.secrets."personal/env/coding-agents".path or "";

  wrappedPkg = pkgs.symlinkJoin {
    name = "${cfg.package.name}-wrapped";
    nativeBuildInputs = [ pkgs.makeWrapper ];
    paths = [ cfg.package ];
    postBuild = ''
      wrapProgram "$out/bin/pi" \
        --run 'if [[ -r "${envFile}" ]]; then set -a; source "${envFile}"; set +a; fi' \
        --run 'if [[ "''${TERM_PROGRAM:-}" == herdr && -z "''${PI_HYPERLINKS:-}" ]]; then export PI_HYPERLINKS=1; fi' \
        --set NPM_CONFIG_PREFIX "/home/atimofeev/.pi/npm/" \
        --set AWS_PROFILE "ai" \
        --unset AWS_ACCESS_KEY_ID \
        --unset AWS_SECRET_ACCESS_KEY \
        --unset AWS_SESSION_TOKEN \
        --set PI_CACHE_RETENTION long \
        --set PI_SKIP_VERSION_CHECK 1 \
        --set PI_TELEMETRY 0 \
        --set SHELL "${pkgs.bashInteractive}/bin/bash" \
        --prefix PATH : "${
          lib.makeBinPath [
            pkgs.ripgrep
            pkgs.nodejs_latest
            pkgs.wlinhibit
          ]
        }" \
        --prefix LD_LIBRARY_PATH : "${pkgs.stdenv.cc.cc.lib}/lib"
    '';
  };

in
{
  options.custom-hm.applications.pi-coding-agent = {
    enable = lib.mkEnableOption "pi-coding-agent bundle";
    package = lib.mkPackageOption pkgs "pi-coding-agent" { };
  };

  config = lib.mkIf cfg.enable {
    home.packages = [ wrappedPkg ];

    home.file.".pi/codex-helpers".source = "${pkgs.pi-codex-conversion-helpers}";
  };
}
