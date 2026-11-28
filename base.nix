{ config, pkgs, inputs, ... }:

{
  imports = [
    ./display/greetd.nix
    ./desktop/niri.nix
    ./desktop/umbriel.nix
   # ./desktop/plasma.nix
    ./users
    ./modules/cli.nix
    ./modules/apps.nix
    ./modules/shell.nix
    ./modules/env.nix
    ./modules/theme.nix
    inputs.home-manager.nixosModules.home-manager
  ];

# Turn flakes on and trust third-party binary caches.
 nix.settings = {
    experimental-features = [
      "nix-command"
      "flakes"
    ];
    trusted-users = [
      "root"
      "mdusome"
    ];
    substituters = [
      "https://cache.nixos.org/"
      "https://nyx-cache.chaotic.cx/"
      "https://noctalia.cachix.org"
      "https://umbriel.cachix.org"
    ];
    trusted-public-keys = [
      "nyx-cache.chaotic.cx:dJxTrgMC3V3cFfyIiBQDQorG6k1LsqurH/srpMSq7qk="
      "noctalia.cachix.org-1:pCOR47nnMEo5thcxNDtzWpOxNFQsBRglJzxWPp3dkU4="
      "umbriel.cachix.org-1:JfNq/2yg2S6D6z4Z2dVSZrZlDPQTKtexB6GAVLD98nw="
    ];
  };

  # Keep Chaotic binary cache enabled for cachyos packages.
  chaotic.nyx.cache.enable = true;


  # Bootloader
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;
  boot.loader.systemd-boot.configurationLimit = 10;

  # CachyOS kernel from Chaotic Nyx
  boot.kernelPackages = pkgs.linuxPackages_cachyos;

  #Networking
  networking.networkmanager.enable = true;
  networking.firewall.enable = true;
  services.gvfs = {
  enable = true;
  package = pkgs.gnome.gvfs;
};

  services.gnome.gnome-keyring.enable = true; 
  security.pam.services.greetd.enableGnomeKeyring = true;
  #security.polkit.enable = true;

  # Bluetooth
  hardware.bluetooth.enable = true;
  hardware.bluetooth.powerOnBoot = true;

   
  services.power-profiles-daemon.enable = true;
  services.upower.enable = true;

  services.speechd.enable = false;

  # Fonts
fonts.packages = with pkgs; [
  noto-fonts
  noto-fonts-cjk-sans
  noto-fonts-color-emoji
  nerd-fonts.roboto-mono
  corefonts
];  
  # Optional but recommended for better app compatibility
  fonts.fontconfig.enable = true;

  # Clean up old generations
  nix.gc = {
  automatic = true;
  dates = "daily";
  options = "--delete-older-than 7d";
};

  time.timeZone = "America/Toronto";
  i18n.defaultLocale = "en_CA.UTF-8";

  #Hardware
hardware.graphics = {
  enable = true;
  enable32Bit = true;

  extraPackages = with pkgs; [
    mesa
    libglvnd
    intel-media-driver
    intel-vaapi-driver
    libva-vdpau-driver
    libvdpau-va-gl
  ];

  extraPackages32 = with pkgs.pkgsi686Linux; [
    mesa
    libglvnd
    intel-vaapi-driver
    libva-vdpau-driver
    libvdpau-va-gl
  ];
};
#  hardware.graphics.enable = true;
#  hardware.graphics.enable32Bit = true; 

  # Printing
  services.printing.enable = true;
  services.printing.drivers = with pkgs; [
    splix
  ];

  # Use Flatpak for large third-party desktop apps.
  services.flatpak.enable = true;

  # Audio (PipeWire)
  services.pulseaudio.enable = false;
  security.rtkit.enable = true;

  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
  };

services.accounts-daemon.enable = true;
programs.fuse.userAllowOther = true;
  programs.nix-ld.enable = true;

  nixpkgs.config.allowUnfree = true;

  system.stateVersion = "26.05";

  # Home Manager configuration
  home-manager = {
    extraSpecialArgs = {
      inherit inputs;
    };
    useGlobalPkgs = true;
    useUserPackages = true;
    users.mdusome = {
      imports = [ ./home/mdusome.nix ];
    };
    sharedModules = [
      {
        home.enableNixpkgsReleaseCheck = false;
      }
    ];
  };
}

