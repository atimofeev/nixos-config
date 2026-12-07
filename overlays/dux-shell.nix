{ inputs, ... }:
final: _prev:
{
  dms-shell = inputs.dux-shell.packages.${final.stdenv.hostPlatform.system}.dms-shell.overrideAttrs (old: {
    nativeBuildInputs = (old.nativeBuildInputs or [ ]) ++ [
      final.makeWrapper
    ];
    # NOTE: https://github.com/duxlabs-dev/dux-shell/issues/4562
    patches = (old.patches or [ ]) ++ [ ./patches/dms-networkmanager-external-auth-dialog.patch ];
    postCheck = (old.postCheck or "") + ''
      go test ./internal/server/network
    '';
    postFixup = (old.postFixup or "") + ''
      wrapProgram "$out/bin/dms" \
        --prefix PATH : ${final.lib.makeBinPath [ final.gpauth ]}
    '';
  });
}
