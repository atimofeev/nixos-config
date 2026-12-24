{
  lib,
  fetchFromGitHub,
  buildGoModule,
}:

buildGoModule rec {
  pname = "kubectl-login";
  version = "1.5.2";

  src = fetchFromGitHub {
    owner = "OpenUnison";
    repo = "openunison-cli";
    tag = "v${version}";
    hash = "sha256-QMqRzxg6hyUttVctC1LrqzVHK3hk5oPyLXyYhwGqfUg=";
  };

  vendorHash = "sha256-EIBuhoWtOBEuBvZWRH99Xj4CgJtkLZcGThSD2zmT69M=";

  # NOTE: fixes nix store path hardcode in generated kubeconfigs
  postPatch = ''
    substituteInPlace cmd/login.go \
      --replace-fail \
        'return filepath.EvalSymlinks(exePath)' \
        'return filepath.Base(exePath), nil'
  '';

  postInstall = ''
    mv $out/bin/openunison-cli $out/bin/kubectl-login
  '';

  meta = {
    description = "kubectl plugin to automate authentication";
    homepage = "https://github.com/OpenUnison/openunison-cli";
    changelog = "https://github.com/OpenUnison/openunison-cli/releases/tag/v${version}";
    mainProgram = "kubectl-login";
    license = lib.licenses.asl20;
    maintainers = [ lib.maintainers.atimofeev ];
  };
}
