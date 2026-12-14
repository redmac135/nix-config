{
  lib,
  config,
  pkgs,
  ...
}: {
  nixpkgs.config.allowUnfreePredicate = pkg: lib.getName pkg == "copilot-language-server";

  environment.etc."claude-code/managed-settings.json".text = builtins.toJSON {
    # Never add "Generated with Claude Code" or Co-Authored-By trailers.
    attribution = {
      commit = "";
      pr = "";
      sessionUrl = false;
    };
    # Load repository AGENTS.md files even when a project also has CLAUDE.md.
    pluginConfigs = {
      "cc-plugin-agents-md@builtin" = {
        options.instructionFiles = "claude-md-and-agents-md";
      };
    };
  };

  wsl.enable = true;
  wsl.defaultUser = "ezhao";

  users.users.ezhao = {
    isNormalUser = true;
    extraGroups = [
      "wheel"
      "docker"
      "dialout"
    ];
    shell = pkgs.zsh;
    openssh.authorizedKeys.keys = [
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIGwaOLmlmVgJwwxG/ColvYAL/D0ZehXqnFiPgV/DEwzw ezhao@onhandwsl"
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIPYWG5w0FgJtRaRbwU6VI441YHvY1UIkMPWTaMksr/9s ezhao@pancakewsl"
    ];
  };

  # usbipd-wsl invokes modprobe when attaching USB devices from Windows.
  environment.systemPackages = [pkgs.kmod] ++ lib.optionals (config.networking.hostName == "pancakewsl") [pkgs.infinitary];

  # Infinitary registers its secret-approval policy through the system profile.
  security.polkit.enable = lib.mkIf (config.networking.hostName == "pancakewsl") true;

  # Enable Docker daemon at system level
  virtualisation.docker.enable = true;

  services.avahi = {
    enable = true;
    nssmdns4 = true;
  };

  services.openssh = {
    enable = true;

    settings = {
      PubkeyAuthentication = true;
      PasswordAuthentication = true;
      KbdInteractiveAuthentication = false;
      PermitRootLogin = "no";
    };
  };

  services.tailscale = {
    enable = true;
  };

  networking.firewall.trustedInterfaces = ["tailscale0"];

  # mirror Arch wsl fix: https://gitlab.archlinux.org/archlinux/archlinux-wsl/-/work_items/16
  systemd.services."getty@tty1".enable = false;

  programs.zsh.enable = true;

  # Lets mise's prebuilt Node.js and Python binaries run.
  programs.nix-ld = {
    enable = true;
    libraries = [
      pkgs.glib
      pkgs.nspr
    ];
  };

  nix.settings = {
    experimental-features = [
      "nix-command"
      "flakes"
    ];
  };

  system.stateVersion = "26.05";
}
