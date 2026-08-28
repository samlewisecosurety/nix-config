{ ... }:

{
  programs.tmux = {
    enable = true;
    mouse = true;

    extraConfig = ''
      set -g mouse on
      set -s set-clipboard on
      set -as terminal-features ",*:clipboard"
      set -g history-limit 100000
      set -g copy-command "clip.exe"

      bind-key -n C-S-c copy-mode
      bind-key -n C-S-v paste-buffer
    '';
  };
}
