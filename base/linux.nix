{ config, pkgs, ... }:

let
  username = config.primaryUser.username;
in
{
  # NOTE: file adapted sector-by-sector from upstream khuedoan/dotfiles.
  #
  # Sectors: disko (dual-boot: ESP + swap + root, last 475G of the disk
  #          left free for Windows) | boot | hardware | networking |
  #          systemd | time/i18n (Europe/Rome, it_IT.UTF-8, console keymap
  #          it; RTC stays UTC, see the note below for Windows) |
  #          services | programs | security | users/home-manager/vmVariant
  #
  # Open points:
  #   1. initialPassword is a plaintext placeholder ("CAMBIAMI"), kept on
  #      purpose: change it after the first login with `passwd`.
  #   2. Add SSH public key(s) in authorizedKeys below when available.

  disko.devices = {
    disk = {
      main = {
        type = "disk";
        content = {
          type = "gpt";
          partitions = {
            ESP = {
              size = "1G";
              type = "EF00";
              content = {
                type = "filesystem";
                format = "vfat";
                mountpoint = "/boot";
                mountOptions = [ "umask=0077" ];
              };
            };
            # Swap partition for hibernation (suspend-then-hibernate, see
            # hosts/And-Z13.nix). A partition instead of a swapfile, so
            # resume needs no resume_offset: `resumeDevice = true` sets
            # boot.resumeDevice automatically. Keep it >= RAM size.
            swap = {
              size = "32G";
              content = {
                type = "swap";
                resumeDevice = true;
              };
            };
            # DUAL BOOT: root takes everything except the last 475G of the
            # disk, left unallocated for the Windows installer (it creates
            # MSR, recovery and C: in that free space). Notes:
            #  - The 1G ESP stays FIRST and will be SHARED with Windows
            #    (its files land in /boot/EFI/Microsoft/... after install)
            #  - Sizes use sgdisk units ("G" = GiB); a negative `end` is an
            #    offset from the end of the disk
            root = {
              end = "-475G";
              content = {
                type = "filesystem";
                format = "ext4";
                mountpoint = "/";
              };
            };
          };
        };
      };
    };
  };

  boot = {
    loader = {
      systemd-boot.enable = true;
      # Keep the shared 1G ESP from filling up with old kernels/initrds.
      systemd-boot.configurationLimit = 10;
      efi.canTouchEfiVariables = true;
      # DUAL BOOT: upstream had `timeout = 0` (instant boot, menu hidden).
      # With Windows installed on the shared ESP, systemd-boot detects it
      # automatically and shows it in the menu; a short timeout gives time
      # to select it. Pressing keys during boot also pauses the menu.
      timeout = 3;
      # REFERENCE (not needed with a shared ESP, auto-detection applies):
      # manual Windows entry would look like:
      #
      # extraEntries = {
      #   "windows.conf" = ''
      #     title  Windows
      #     efi    /EFI/Microsoft/Boot/bootmgfw.efi
      #   '';
      # };
      #
      # Only useful if Windows ends up on ANOTHER ESP/drive; in that case
      # the cleaner option is `boot.loader.systemd-boot.windows`.
    };
    plymouth.enable = true;
    consoleLogLevel = 3;
    kernelParams = [
      "quiet"
      "udev.log_level=3"
    ];
    # DECIDED: ARM64 emulation removed (no cross-arch builds needed).
    # Re-add only if you ever build for ARM devices:
    #
    # binfmt.emulatedSystems = [ "aarch64-linux" ];

    # ACTIVATED: CIFS/SMB kernel support, to mount SMB shares as local
    # filesystems (mount -t cifs, fstab, ...). Browsing shares in the
    # file manager is handled by gvfs regardless.
    supportedFilesystems = [ "cifs" ];
  };

  # DONE: kept as-is. enableAllHardware loads all available drivers
  # (covers generic peripherals); the Z13-specific profile comes from
  # nixos-hardware via the flake (lenovo-thinkpad-z13-gen1), which
  # complements (does not replace) this.
  hardware = {
    enableAllHardware = true;
    # Wi-Fi / GPU firmware blobs (enableAllHardware only loads modules).
    enableRedistributableFirmware = true;
    bluetooth.enable = true;
  };

  # DONE: decisions applied.
  #  - nftables: modern backend for the firewall rules (kept)
  #  - networkmanager: connection manager for wifi/ethernet (essential)
  #  - wifi.powersave: ADDED — lower wifi battery drain; disable if you
  #    ever notice flaky connections
  #  - firewall: default NixOS firewall, all inbound ports CLOSED
  #    (desktop use; if you later need SSH from LAN, add
  #    allowedTCPPorts = [ 22 ] AND re-enable services.openssh)
  #  - checkReversePath "loose": kept (harmless, sensible on roaming
  #    networks)
  networking = {
    nftables.enable = true;
    networkmanager = {
      enable = true;
      wifi.powersave = true;
    };
    firewall = {
      checkReversePath = "loose";
    };
  };

  # DONE: kept as-is (an optimization, not a customization).
  # Disables NetworkManager-wait-online: on a laptop booted away from
  # home (no wifi in range) that service would block network-dependent
  # services until its timeout. Disabling it makes boot fast whether
  # a network is available or not; services needing the network retry
  # on their own.
  systemd = {
    services = {
      NetworkManager-wait-online = {
        enable = false;
      };
    };
  };

  # DONE: localized to Italy (upstream values kept as comments).
  # NOTE dual-boot: the RTC stays on UTC (Linux default). On the Windows
  # side, set the registry key RealTimeIsUniversal (HKLM\SYSTEM\
  # CurrentControlSet\Control\TimeZoneInformation, DWORD
  # RealTimeIsUniversal = 1, then resync the clock in Windows), so the
  # clock does not drift by one hour when switching OS.
  time.timeZone = "Europe/Rome";
  # time.timeZone = "Asia/Ho_Chi_Minh";  # upstream

  i18n = {
    defaultLocale = "it_IT.UTF-8";
    # defaultLocale = "en_US.UTF-8";  # upstream
    # ADDED: Italian keyboard layout for the text consoles (TTYs).
    # Without it, accent keys are unreachable in rescue situations.
    # The graphical session is handled separately by niri.
    console.keyMap = "it";
  };

  # DONE: decisions applied.
  #  - REMOVED openssh (inbound-only daemon; outgoing ssh needs nothing
  #    here. Re-add both lines below if you ever accept incoming SSH):
  #
  #    openssh = {
  #      enable = true;
  #      settings = {
  #        PasswordAuthentication = false;
  #      };
  #    };
  #
  #  - REMOVED tailscale (replaced by WireGuard, see placeholder below)
  #  - KEPT dbus (system messaging bus: essential), blueman (bluetooth
  #    tray), gvfs (network shares / phone mounts in the file manager),
  #    ratbagd (advanced mouse configuration via piper)
  services = {
    dbus.enable = true;
    blueman.enable = true;
    gvfs.enable = true;
    ratbagd.enable = true;

    # PLACEHOLDER — WireGuard. Two ways, choose when you have your
    # peer/endpoint data (keys, IPs):
    #
    # 1) Always-on tunnel, declarative here in `networking`:
    #
    #    networking.wireguard.interfaces.wg0 = {
    #      # privateKeyFile, address, peers (endpoint, allowedIPs, key)
    #    };
    #
    # 2) On-demand profiles via NetworkManager (more flexible):
    #    install wireguard-tools in the GUI/user module, then import
    #    .conf files: nmcli connection import type wireguard file=x.conf
    #
    # Nothing is enabled now: an empty/placeholder tunnel would break
    # the build.
  };

  # DONE: nix-ld kept (lets precompiled binaries find their shared
  # libraries — useful for proprietary/downloaded software).
  # REMOVED mosh (incoming-only remote shell; useless with openssh
  # removed and firewall closed). Re-add both together if you ever
  # accept remote sessions:
  #
  # programs.mosh.enable = true;
  # (plus openssh block above, plus firewall ports)
  programs = {
    nix-ld.enable = true;
  };

  # DONE: all kept.
  #  - polkit: authorization for privileged GUI actions (essential)
  #  - rtkit: real-time priority for audio (PipeWire), no crackles
  #  - tpm2: TPM chip support — DECIDED KEEP.
  #    Why: it backs the TPM-based SSH agent (ssh-tpm-agent, in the
  #    home-manager block below), which stores SSH private keys INSIDE
  #    the chip. Relevant for OUTGOING connections only (authenticating
  #    yourself to remote machines / Git remotes). Today the user logs
  #    in with username+password (works via the plain ssh client,
  #    unaffected); the agent is dormant until key-based auth is adopted.
  #    Path when that day comes: ssh-keygen -t ed25519 -> ssh-copy-id
  #    user@server (classic keys first; migrate to TPM later if wanted,
  #    using ssh-tpm-add), then list the pubkey in authorizedKeys below.
  #    Note: TPM keys are bound to this machine's chip (no portable
  #    backup); classic file-based keys remain portable.
  security = {
    polkit.enable = true;
    rtkit.enable = true;
    tpm2.enable = true;
  };

  # DONE: podman removed (decided: not using containers). Original
  # block kept as comment for reference:
  #
  # virtualisation.podman = {
  #   enable = true;
  #   dockerCompat = true;
  #   dockerSocket.enable = true;
  #   autoPrune = {
  #     enable = true;
  #     flags = [ "--all" "--volumes" ];
  #   };
  # };
  #
  # vmVariant below is a separate, unrelated thing: it configures the
  # VM *test* environment (make test / nixos-rebuild build-vm) and stays.

  # This value determines the NixOS release from which the default
  # settings for stateful data, like file locations and database versions
  # on your system were taken. It's perfectly fine and recommended to leave
  # this value at the release version of the first install of this system.
  # Before changing this value read the documentation for this option
  # (e.g. man configuration.nix or on https://nixos.org/nixos/options.html).
  # DO NOT bump this value when updating NixOS later.
  system.stateVersion = "26.11"; # Did you read the comment?

  # DONE sector: adapted.
  #  - Groups CLEANED: "podman" removed (group no longer exists without
  #    podman), "libvirtd" removed (nothing enables libvirtd in our
  #    config; re-add BOTH the group and virtualisation.libvirtd.enable
  #    if you later add VMs). Kept: wheel (sudo), networkmanager, video,
  #    tpm2 tssGroup (access to the TPM device for ssh-tpm-agent, kept).
  #  - SSH keys: EMPTY list (upstream authorized-keys.nix no longer
  #    imported — it contained the author's keys). To add later:
  #      openssh.authorizedKeys.keys = [ "ssh-ed25519 AAAA... user@host" ];
  #  - Password: initialPassword (plaintext, hashed by NixOS at first
  #    boot). Change it after the first login with `passwd`.
  users.users.${username} = {
    isNormalUser = true;
    extraGroups = [
      "wheel"
      "networkmanager"
      "video"
      config.security.tpm2.tssGroup

      # Removed (kept for reference):
      # "podman"   # group gone with podman removal
      # "libvirtd" # nothing enables libvirtd in this config
    ];
    # Empty on purpose: the upstream authorized-keys.nix (the upstream
    # author's public keys) was deleted.
    # TODO: add your own public key(s) here when you generate them.
    openssh.authorizedKeys.keys = [ ];
    shell = pkgs.zsh;

    # Plaintext initial password (kept on purpose): "CAMBIAMI".
    # Change it after the first login with `passwd`.
    initialPassword = "CAMBIAMI";
  };

  home-manager.users.${username} = {
    home.stateVersion = "26.11"; # same rule as system.stateVersion: set
    # at first install, never bump afterwards.
    services.ssh-tpm-agent.enable = true; # TPM-backed SSH agent (decided
    # keep; dormant until key-based SSH auth is adopted — see security
    # block comment for the adoption path)
  };

  virtualisation.vmVariant = {
    virtualisation.qemu.options = [
      "-device virtio-vga-gl"
      "-display gtk,gl=on"
    ];
    users.users.${username}.password = "testvm"; # test VM ONLY, not real
  };
}
