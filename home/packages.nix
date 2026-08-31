{ pkgs,... }:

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
    azure-cli
    terraform
    graphviz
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
  ];
}
