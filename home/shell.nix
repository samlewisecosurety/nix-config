{ ... }:

{
  programs.zsh = {
    enable = true;
    enableCompletion = true;
    autosuggestion.enable = true;
    syntaxHighlighting.enable = true;

    shellAliases = {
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
      cd
      export PATH="$HOME/.nix-profile/bin:$PATH"
      

      eval "$(starship init zsh)"
      eval "$(zoxide init zsh)"
      eval "$(fzf --zsh)"
    '';
  };

  programs.starship = {
    enable = true;

    settings = {
      
      format = "$directory$git_branch$terraform$cmd_duration$line_break$character";
      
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
}
