{ config, pkgs, ... }:


{
  home.username = "saml";
  home.homeDirectory = "/home/saml";
  home.stateVersion = "24.11";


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
    npm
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
    caCertificates

    # Terminal tools
    tmux
    zsh
    zsh-autosuggestions
    starship
    zoxide
  ];


  programs.zsh = {
    enable = true;

    enableCompletion = true;
    autosuggestion.enable = true;
    syntaxHighlighting.enable = true;

    shellAliases = {
      fd = "fd";
      ll = "eza -lah --icons";
      lt = "eza --tree --level=2";
      cat = "bat";

      c = "clear";
      vim = "nvim";
      tf = "terraform";
      ga = "git add";
      gph = "git push";
      gpl = "git pull";
      gch = "git checkout";
      ".." = "cd ..";
      t = "tmux";
      ta = "tmux attach -t";
      tn = "tmux new -s";
      tls = "tmux ls";
    };

    initContent = ''
      eval "$(starship init zsh)"
      eval "$(zoxide init zsh)"
      eval "$(fzf --zsh)"
    ];
  };

  programs.starship = {
    enable = true;

    settings = {
      format = "$directory$git_branch$terraform$cmd_duration\\n$character";

      directory.style = "bold cyan";


      git_branch = {
        format = " on [$symbol$branch]($style)";
        symbol = " ";
        style = "bold purple";
      };

      terraform = {
        format = " via [$symbol$workspace]($style)";
        symbol = "💠 ";
        style = "bold blue";
      };

      cmd_duration = {
        min_time = 0;
        format = " took [$duration]($style)";
        style = "bold yellow";
      };

      character = {
        success_symbol = "[❯](bold green)";
        error_symbol = "[❯](bold red)";
      };
    };
  };

  programs.git = {
    enable = true;
    userName = "Your Name";
    userEmail = "you@example.com";
  };

  programs.tmux = {
    enable = true;
    mouse = true;

    extraConfig = ''
      set -s set-clipboard on
      set -as terminal-features ',*:clipboard'
      set -g copy-command 'clip.exe'
      set -g history-limit 100000

      bind-key -T copy-mode y send-keys -X copy-pipe-and-cancel
      bind-key -T copy-mode-vi y send-keys -X copy-pipe-and-cancel
      bind-key p paste-buffer
    '';
  };

  programs.home-manager.enable = true;
}
