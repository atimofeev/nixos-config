{
  lib,
  fetchFromGitHub,
  vault,
  versionCheckHook,
  buildGoModule,
}:

let
  version = "0.1.4";
in
buildGoModule {
  pname = "vault-kv-mv";
  inherit version;

  src = fetchFromGitHub {
    owner = "xbglowx";
    repo = "vault-kv-mv";
    tag = "v${version}";
    hash = "sha256-bUmN4hBS0GQbVEcd7OAVRtMNn87nmS2Xxazfo+RG6K0=";
  };

  vendorHash = "sha256-OgLBxIaB8lrgQNlL3/Yt1rnXuGyLMTG87GtDGQbnqr4=";

  ldflags = [ "-X main.Version=${version}" ];

  # Replace only the Docker fixture; keep the upstream KV setup and move tests.
  nativeCheckInputs = [ vault ];
  preCheck = ''
    sed -i '
      /"context"/d
      /"github.com\/testcontainers/d
      /ctx := context.Background()/,/config.Address =/c\
        config := api.DefaultConfig()
      /closer := func()/,/return client, unsealKeys, closer/c\
        return client, unsealKeys, func() {}
    ' vault-kv-mv_test.go

    export VAULT_ADDR=http://127.0.0.1:8200
    vault server -dev -dev-no-store-token -dev-root-token-id=root > "$TMPDIR/vault.log" 2>&1 &
    vaultPid=$!
  '';
  postCheck = ''
    kill "$vaultPid"
  '';

  doInstallCheck = true;
  nativeInstallCheckInputs = [ versionCheckHook ];

  meta = with lib; {
    homepage = "https://github.com/xbglowx/vault-kv-mv";
    description = "Easily move Hashicorp Vault keys to different paths";
    license = licenses.mpl20;
    mainProgram = "vault-kv-mv";
    maintainers = with maintainers; [ atimofeev ];
  };
}
