{ pkgs, ... }:

{
  home.packages = with pkgs; [
    bat
    btop
    coreutils
    curl
    diffutils
    eza
    fd
    fzf
    gawk
    gnugrep
    gzip
    jq
    ripgrep
    shellcheck
    tree
    unzip
    wget
    yq
    zip
    opencode

    git
    gh
    (azure-cli.withExtensions [
      azure-cli.extensions.log-analytics
    ])
    terraform
    snowflake-cli
    graphviz
    gcc
    gnumake
    go
    nodejs
    pnpm
    typescript
    eslint
    prettier

    pipx
    (python3.withPackages (pythonPackages: with pythonPackages; [
      pip
      virtualenv
    ]))
    uv

    rustc
    cargo
    sqlite
    visidata
    gnupg
    openssh
    cacert
    tmux
    zsh
    zsh-autosuggestions
    starship
    zoxide
    vscode
  ]
  ++ lib.optional stdenv.hostPlatform.isLinux perf
  ++ lib.optional stdenv.hostPlatform.isDarwin colima;
}
