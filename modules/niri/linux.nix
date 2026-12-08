{
  config,
  pkgs,
  ...
}:

{
  programs.zsh.loginShellInit = ''
    if [ -z "$WAYLAND_DISPLAY" ] && [ "''${XDG_VTNR:-0}" -eq 1 ]; then
      exec niri-session -l
    fi
  '';

  programs.niri.enable = true;

  environment.systemPackages = with pkgs; [
    pkgs.unstable.noctalia # shell/bar/launcher, spawned by the niri config
    soteria # polkit agent, spawned by the niri config
    wl-clipboard # wl-copy: used by the otp + emo scripts
  ];

  home-manager.users.${config.primaryUser.username}.gtk = {
    enable = true;
    colorScheme = "dark";
  };
}
