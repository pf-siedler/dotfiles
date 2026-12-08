{ pkgs, inputs, ... }:
let
  # claude-code のみ unstable の nixpkgs を参照する
  unstablePkgs = import inputs.nixpkgs-unstable {
    inherit (pkgs.stdenv.hostPlatform) system;
    config = { allowUnfree = true; };
  };
in
{
  home.username = "pf-siedler";
  home.homeDirectory = "/Users/pf-siedler";
  home.packages = [
    unstablePkgs.claude-code
    unstablePkgs.herdr
    # DataDog/pup (nixpkgs の pup は ericchiang/pup という別物)
    unstablePkgs.datadog-pup
  ];
  # nixpkgs 版 claude-code は組み込みのルート CA ストアを持たないため明示的に渡す
  home.sessionVariables.NODE_EXTRA_CA_CERTS = "${pkgs.cacert}/etc/ssl/certs/ca-bundle.crt";
  # リポジトリ・ディレクトリごとに同じプロバイダを重複ダウンロードしないよう共有キャッシュを使う
  # （ディレクトリは Terraform が作らないので事前に作っておくこと）
  home.sessionVariables.TF_PLUGIN_CACHE_DIR = "$HOME/.terraform.d/plugin-cache";
  codex.standardPackages.enable = true;
  nix = {
    package = pkgs.nixVersions.stable;
    extraOptions = ''
      experimental-features = nix-command flakes
      extra-trusted-users = ${builtins.getEnv "GHE_USERNAME"}
      extra-access-tokens = github.com=${builtins.getEnv "GHE_TOKEN"}
    '';
  };
}
