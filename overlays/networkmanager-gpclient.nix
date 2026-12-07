final: prev:
{
  networkmanager-gpclient = prev.networkmanager-gpclient.overrideAttrs (old: {
    # NM 1.58 requires safe file access for user-restricted VPN profiles.
    patches = (old.patches or [ ]) ++ [ ./patches/networkmanager-gpclient-private-profiles.patch ];
    postInstallCheck = (old.postInstallCheck or "") + ''
      grep -Fx 'supports-safe-private-file-access=true' \
        "$out/lib/NetworkManager/VPN/nm-gpclient-service.name"
      test -x ${final.openconnect}/libexec/openconnect/hipreport.sh
    '';
    postPatch = (old.postPatch or "") + ''
      substituteInPlace src/nm-gpclient-service.c \
        --replace-fail '#define NM_GPCLIENT_TRUSTED_HIP_SCRIPT ""' \
          '#define NM_GPCLIENT_TRUSTED_HIP_SCRIPT "${final.openconnect}/libexec/openconnect/hipreport.sh"'
    '';
  });
}
