{ config, lib, pkgs, inputs, username, hostname, ... }:

let
  cores = 8;
in
{
  imports = [
    ./hardware/mbp-intel.nix
  ];

  boot.loader = {
    systemd-boot = {
      enable = true;
      configurationLimit = 7;
    };
    efi = {
      canTouchEfiVariables = true;
    };
  };

  boot.kernelModules = [ "wl" ];
  boot.blacklistedKernelModules = [ "b43" "bcma" ];
  boot.extraModulePackages = [ config.boot.kernelPackages.broadcom_sta ];
  boot.extraModprobeConfig = ''
    options hid_apple fnmode=2
  '';

  console = {
    useXkbConfig = true;
  };

  hardware.facetimehd = {
    enable = true;
  };

  networking = {
    hostName = "${hostname}";
    networkmanager = {
      enable = true;
    };
  };

  services.desktopManager = {
    cosmic = {
      enable = true;
    };
  };

  services.displayManager = {
    cosmic-greeter = {
      enable = true;
    };
  };

  services.fstrim = {
    enable = true;
  };

  services.libinput = {
    enable = true;
  };

  services.mbpfan = {
    enable = true;
  };

  services.pipewire = {
    enable = true;
    pulse = {
      enable = true;
    };
  };

  services.xserver = {
    xkb = {
      layout = "es";
      options = "ctrl:nocaps,altwin:swap_lalt_lwin,ctrl:swap_rwin_rctl";
    };
  };

  programs.firefox = {
    enable = true;
  };

  programs.git = {
    enable = true;
    config = {
      alias = {
        br = "branch";
        ca = "commit --amend";
        ci = "commit";
        co = "checkout";
        di = "diff";
        ds = "diff --cached";
        st = "status --short --branch";
      };
    };
  };

  programs.htop = {
    enable = true;
  };

  programs.vim = {
    enable = true;
  };

  programs.zsh = {
    enable = true;
    enableBashCompletion = false;
    enableCompletion = false;
    promptInit = "";
  };

  environment.interactiveShellInit = ''
    # less colors for man pages
    export LESS_TERMCAP_mb=$'\e[01;94m'       # begin blinking
    export LESS_TERMCAP_md=$'\e[01;94m'       # begin bold
    export LESS_TERMCAP_me=$'\e[0m'           # end mode
    export LESS_TERMCAP_us=$'\e[01;91m'       # begin underline
    export LESS_TERMCAP_ue=$'\e[0m'           # end underline
  '';

  environment.pathsToLink = [
    "/share/zsh"
  ];

  environment.shellAliases = {
    ls = "ls --literal --color=auto -v";
    dir = "ls --literal --color=auto -v";
    vdir = "ls --literal --color=auto -v";
    grep = "grep --color=auto";
    fgrep = "fgrep --color=auto";
    egrep = "egrep --color=auto";
    sudo = "sudo ";
  };

  environment.shells = with pkgs; [
    bashInteractive
    zsh
  ];

  environment.systemPackages =
    with pkgs;
    [
      ncdu
      ranger
    ]
    ++ lib.optionals config.services.xserver.enable [
      xclip
    ]
    ++ lib.optionals config.services.desktopManager.cosmic.enable [
      wl-clipboard
    ];

  environment.variables = {
    EDITOR = "vim";
    VISUAL = "vim";
    MAKEFLAGS = "-j${lib.toString cores}";
  };

  fonts.packages = [
    pkgs.vista-fonts
  ];

  time.timeZone = "America/Santiago";

  i18n = {
    defaultLocale = "en_US.UTF-8";
  };

  security.sudo = {
    wheelNeedsPassword = false;
  };

  users.users = {
    ${username} = {
      isNormalUser = true;
      extraGroups = [ "wheel" "networkmanager" ];
      shell = pkgs.zsh;
    };
  };

  nix = {
    settings = {
      cores = cores;
      experimental-features = [ "nix-command" "flakes" ];
      keep-derivations = true;
      keep-outputs = false;
      use-xdg-base-directories = true;
    };
    gc = {
      automatic = true;
      dates = "weekly";
      options = "--delete-older-than 7d";
    };
    registry = {
      system.flake = inputs.self;
      nixpkgs.flake = inputs.nixpkgs-nixos;
      unstable.flake = inputs.nixpkgs-unstable;
    };
  };

  nixpkgs = {
    config = {
      allowUnfree = true;
      permittedInsecurePackages = [
        "broadcom-sta-6.30.223.271-63-6.18.69"
      ];
    };
  };

  system.stateVersion = "26.11";
}
