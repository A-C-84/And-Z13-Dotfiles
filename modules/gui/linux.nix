{
  config,
  pkgs,
  ...
}:

{
  # REVIEWED. Changes vs upstream:
  #
  #  - REMOVED fcitx5 entirely: with only it/us layouts, niri handles
  #    keyboard switching natively (input.keyboard.layout is set in the
  #    niri config). Upstream block kept commented below for reference.
  #  - REMOVED zed-editor, pkgs.unofficial.t3code-desktop, virt-manager /
  #    libvirtd, gpu-screen-recorder (and its toggle-recording script:
  #    no keybinding used it)
  #  - LocalSend via programs.localsend: openFirewall opens port 53317,
  #    needed to receive files (the firewall is otherwise closed)
  #  - ADDED feh (config in dotfiles/home/.config/feh). Fonts live in
  #    modules/gui/default.nix; wl-clipboard in modules/niri/linux.nix
  #  - KEPT: pipewire, xdg portals, Zen, OnlyOffice, Mailspring, mpv,
  #    zathura, kitty, pcmanfm, pavucontrol, piper
  #
  # noctalia is installed in modules/niri/linux.nix (niri spawns it at
  # startup). zen-browser comes from the zen-browser flake, exposed as
  # `pkgs.zen-browser` by the overlay in flake.nix (not in nixpkgs).
  #
  # VERIFY at next build: exact attribute name in unstable
  # (onlyoffice-desktopeditors vs onlyoffice-bin).

  i18n = {
    # SOLUTION B: input method framework removed. The keyboard layout
    # is set in niri directly, in ~/.config/niri/config.kdl (already there):
    #   input { keyboard { xkb { layout "it" } } }
    # (add ",us" to the layout for a second layout; switching is done
    # with a niri switch-layout bind, see the niri wiki).
    #
    # Upstream block, kept for reference:
    #
    # inputMethod = {
    #   enable = true;
    #   type = "fcitx5";
    #   fcitx5 = {
    #     waylandFrontend = true;
    #     settings = {
    #       inputMethod = {
    #         "Groups/0" = {
    #           "Name" = "Default";
    #           "Default Layout" = "it";
    #           "DefaultIM" = "keyboard-it";
    #         };
    #         "Groups/0/Items/0" = { "Name" = "keyboard-it"; };
    #         "Groups/0/Items/1" = { "Name" = "keyboard-us"; };
    #       };
    #       globalOptions = {
    #         "Behavior" = { "ShowInputMethodInformation" = "False"; };
    #         "Hotkey/TriggerKeys" = { };
    #         "Hotkey/EnumerateForwardKeys" = { "0" = "Control+Shift+space"; };
    #       };
    #     };
    #   };
    # };
  };

  programs = {
    dconf.enable = true;
    localsend = {
      enable = true;
      openFirewall = true;
    };
  };

  xdg.portal = {
    enable = true;
    extraPortals = [
      pkgs.xdg-desktop-portal-gtk
    ];
  };

  services = {
    pipewire = {
      enable = true;
      alsa.enable = true;
      pulse.enable = true;
    };
  };

  home-manager.users.${config.primaryUser.username} = {
    home = {
      packages = [
        # Browser / office (user's choices: Zen instead of Brave,
        # OnlyOffice instead of LibreOffice)
        pkgs.zen-browser
        pkgs.unstable.onlyoffice-desktopeditors

        # Desktop apps
        pkgs.unstable.gnome-sound-recorder
        pkgs.mailspring
        pkgs.libnotify
        pkgs.mpv
        pkgs.pavucontrol
        pkgs.pcmanfm
        pkgs.unstable.piper # ratbagd GUI (mouse config)
        pkgs.xdg-utils
        pkgs.zathura
        pkgs.unstable.kitty
        pkgs.feh

        # Removed (reference):
        # pkgs.kdeconnect-kde  # removed by user (LocalSend instead)
        # pkgs.unstable.zed-editor
        # pkgs.unofficial.t3code-desktop
      ];

      pointerCursor = {
        enable = true;
        name = "Adwaita";
        package = pkgs.adwaita-icon-theme;
      };
    };
  };
}
