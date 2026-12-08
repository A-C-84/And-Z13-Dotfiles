{
  config,
  pkgs,
  platform,
  ...
}:

{
  imports = [
    ./${platform.parsed.kernel.name}.nix
  ];

  fonts.packages = with pkgs; [
    nerd-fonts.fira-code
    nerd-fonts.symbols-only
  ];

 # Con questa modifica non resta alcuna configurazione Home Manager
 # in QUESTO file (il blocco home-manager.users.* è in linux.nix);
 # se in futuro aggiungi altri servizi utente qui, riaggiungi
 # home-manager.users.${config.primaryUser.username} a questo punto.
}
