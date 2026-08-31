{ pkgs, ... }:

{
  home.packages = with pkgs; [
    # Shell and command-line tools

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
    codex.packages.${pkgs.system}.default

    # Git and GitHub
    git
    gh

    # Cloud and infrastructure
    azure-cli
    terraform
    graphviz

    # Languages and development

    gcc
    gnumake

    go
    nodejs
    ocaml
    opam
    pipx
    python3
    python3Packages.pip
    python3Packages.virtualenv
    rustc
    cargo

    # Database and data tools
    sqlite
    visidata

    # Security and remote access
    gnupg
    openssh
    cacert

    # Terminal tools
    tmux
    zsh
    zsh-autosuggestions
    starship
    zoxide

  ];
}
