{ pkgs, ... }:

let
  copyCommand = if pkgs.stdenv.hostPlatform.isDarwin then "pbcopy" else "clip.exe";
in

{
  programs.tmux = {
    enable = true;
    mouse = true;

    extraConfig = ''
      set -g base-index 1 
      setw -g pane-base-index 1

      unbind C-b
      set -g prefix C-a
      bind C-a send-prefix

      set -g mouse on
      set -s set-clipboard on
      set -as terminal-features ",*:clipboard"
      set -g history-limit 100000
      set -g copy-command "${copyCommand}"
      set-option -g status-position top
      set -g status-interval 60
      set -g status-right '#(gh-pr-count) | %H:%M %d-%b-%y'

      bind-key g display-popup -E -w 95% -h 90% 'gh dash'

      bind-key -n C-S-c copy-mode
      bind-key -n C-S-v paste-buffer
    '';
  };
}
