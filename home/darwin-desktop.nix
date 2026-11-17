{ config, lib, pkgs, ... }:

lib.mkIf pkgs.stdenv.hostPlatform.isDarwin (let
  yabai = "${pkgs.yabai}/bin/yabai";
  jq = "${pkgs.jq}/bin/jq";
in {
  home.packages = [ pkgs.yabai ];

  home.file."Pictures/mandelbrot-set.jpg".source = ../assets/mandelbrot-set.jpg;

  home.activation.setWallpaper = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    focus_space() {
      target_space="$1"
      focused_space="$(${yabai} -m query --spaces --space | ${jq} -r '.index')"

      if [ "$focused_space" != "$target_space" ]; then
        ${yabai} -m space --focus "$target_space"
      fi

      attempts=0
      while [ "$focused_space" != "$target_space" ] && [ "$attempts" -lt 20 ]; do
        sleep 0.25
        focused_space="$(${yabai} -m query --spaces --space | ${jq} -r '.index')"
        attempts=$((attempts + 1))
      done

      [ "$focused_space" = "$target_space" ]
    }

    current_space="$(${yabai} -m query --spaces --space | ${jq} -r '.index')"
    for space in $(${yabai} -m query --spaces | ${jq} -r '.[] | select(."is-native-fullscreen" | not) | .index'); do
      focus_space "$space"
      run /usr/bin/osascript -e 'tell application "Finder" to set desktop picture to POSIX file "${config.home.homeDirectory}/Pictures/mandelbrot-set.jpg"'
    done
    focus_space "$current_space"
  '';

  xdg.configFile."ghostty/config".text = ''
    font-size = 14
    macos-titlebar-style = tabs
    window-padding-x = 10
    window-padding-y = 10
  '';

  # This nixpkgs revision does not package Ghostty for aarch64-darwin.
  # The managed config is used by an existing Ghostty installation.

  xdg.configFile."yabai/yabairc" = {
    executable = true;
    text = ''
      ${yabai} -m config layout bsp
      ${yabai} -m config auto_balance on
      ${yabai} -m config window_placement second_child
      ${yabai} -m config window_topmost on
      ${yabai} -m config window_shadow float
      ${yabai} -m config window_opacity on
      ${yabai} -m config active_window_opacity 1.0
      ${yabai} -m config normal_window_opacity 0.95
      ${yabai} -m config split_ratio 0.5
      ${yabai} -m config mouse_follows_focus on
      ${yabai} -m config focus_follows_mouse off
      ${yabai} -m config top_padding 8
      ${yabai} -m config bottom_padding 8
      ${yabai} -m config left_padding 8
      ${yabai} -m config right_padding 8
      ${yabai} -m config window_gap 8
    '';
  };

  launchd.agents.yabai = {
    enable = true;
    config = {
      ProgramArguments = [ yabai ];
      RunAtLoad = true;
      KeepAlive = true;
    };
  };

  services.skhd = {
    enable = true;
    config = ''
      # Focus windows.
      alt - h : ${yabai} -m window --focus west
      alt - j : ${yabai} -m window --focus south
      alt - k : ${yabai} -m window --focus north
      alt - l : ${yabai} -m window --focus east

      # Move windows.
      shift + alt - h : ${yabai} -m window --warp west
      shift + alt - j : ${yabai} -m window --warp south
      shift + alt - k : ${yabai} -m window --warp north
      shift + alt - l : ${yabai} -m window --warp east

      # Change the BSP layout.
      alt - e : ${yabai} -m window --toggle zoom-parent
      shift + alt - e : ${yabai} -m window --toggle zoom-fullscreen
      alt - s : ${yabai} -m window --toggle split
      alt - r : ${yabai} -m space --rotate 90
      alt - b : ${yabai} -m space --balance

      # Resize the focused window.
      ctrl + alt - h : ${yabai} -m window --resize left:-40:0
      ctrl + alt - j : ${yabai} -m window --resize bottom:0:40
      ctrl + alt - k : ${yabai} -m window --resize top:0:-40
      ctrl + alt - l : ${yabai} -m window --resize right:40:0

      # Switch to or move a window to a numbered space.
      alt - 1 : ${yabai} -m space --focus 1
      alt - 2 : ${yabai} -m space --focus 2
      alt - 3 : ${yabai} -m space --focus 3
      alt - 4 : ${yabai} -m space --focus 4
      alt - 5 : ${yabai} -m space --focus 5
      alt - 6 : ${yabai} -m space --focus 6
      alt - 7 : ${yabai} -m space --focus 7
      alt - 8 : ${yabai} -m space --focus 8
      alt - 9 : ${yabai} -m space --focus 9
      shift + alt - 1 : ${yabai} -m window --space 1
      shift + alt - 2 : ${yabai} -m window --space 2
      shift + alt - 3 : ${yabai} -m window --space 3
      shift + alt - 4 : ${yabai} -m window --space 4
      shift + alt - 5 : ${yabai} -m window --space 5
      shift + alt - 6 : ${yabai} -m window --space 6
      shift + alt - 7 : ${yabai} -m window --space 7
      shift + alt - 8 : ${yabai} -m window --space 8
      shift + alt - 9 : ${yabai} -m window --space 9
    '';
  };
})
