{ config, pkgs, ... }:

{
  # REVIEWED item-by-item. Decisions:
  #  - systemPackages: file, killall, python3 KEPT; gcc + gnumake REMOVED
  #    (not a developer; trivially re-addable)
  #  - gnupg.agent: KEPT
  #  - bubblewrap REMOVED (dependency of the removed AI agents — the
  #    upstream comment "AI sandboxing" referred to them); socat KEPT as
  #    a general network utility
  #  - NOTE: this file still consumes `pkgs.unstable` (socat), so the
  #    unstable input/overlay stays. (The `unofficial` overlay branch
  #    has been removed.)

  environment.systemPackages = with pkgs; [
    file
    # gcc      # REMOVED: C compiler (unused)
    # gnumake  # REMOVED: make (unused)
    psmisc # fornisce killall
    python3
  ];

  programs = {
    gnupg.agent.enable = true;
  };

  home-manager.users.${config.primaryUser.username}.home.packages = with pkgs.unstable; [
    # Upstream comment was "# AI sandboxing" — these belonged to the
    # removed unofficial AI tools:
    # bubblewrap  # REMOVED with them
    socat
  ];
}
