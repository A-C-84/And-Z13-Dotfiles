# Applicazioni personali dell'utente (non strettamente legate alla GUI
# di sistema). Signal è qui perché è un uso strettamente personale.
{ config, pkgs, ... }:
let
  username = config.primaryUser.username;
in
{
  home-manager.users.${username}.home.packages = with pkgs.unstable; [
    signal-desktop
  ];
}
