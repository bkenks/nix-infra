{
  config,
  lib,
  pkgs,
  ...
}:

{
  networking.firewall.enable = true;
  # networking.firewall.allowedTCPPorts = [ ];
  # networking.firewall.allowedUDPPorts = [ ];

  environment.systemPackages = with pkgs; [
    vim
    git
    htop
  ];

  environment.shellAliases = {
    ll = "ls -l";
    c = "clear";
    rl = ''exec "$SHELL" -l'';
  };

  services.resolved.enable = true;
  services.openssh.enable = true;

  services.openssh = {
    ports = [
      3204
      22
    ];
    authorizedKeysFiles = lib.mkForce [ "/etc/ssh/authorized_keys.d/%u" ];
    settings = {
      PasswordAuthentication = false;
      KbdInteractiveAuthentication = false;
      PermitRootLogin = "no";
    };
  };

  users.mutableUsers = false;
  users.users = {
    rootish = {
      isNormalUser = true;
      hashedPasswordFile = "/etc/secrets/rootish.hash";
      extraGroups = [
        "wheel"
        "docker"
      ];
      openssh.authorizedKeys.keys = [
        "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIJEElWH2e8RiUDScCY5RS5fL9fy1Oz4P8RJIUB0ti1zZ"
      ];
    };
  };

  security.sudo = {
    wheelNeedsPassword = false;
    execWheelOnly = true;
  };

  nix.settings = {
    experimental-features = [
      "nix-command"
      "flakes"
    ];
    trusted-users = [ "@wheel" ];
    auto-optimise-store = true;
  };

  nix.gc = {
    automatic = true;
    dates = "weekly";
    options = "--delete-older-than 14d";
  };

  boot.loader = {
    systemd-boot.enable = true;
    efi.canTouchEfiVariables = true;
  };

  time.timeZone = "America/New_York";
  i18n.defaultLocale = "en_US.UTF-8";
}
