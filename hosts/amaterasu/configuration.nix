# Edit this configuration file to define what should be installed on
# your system.  Help is available in the configuration.nix(5) man page
# and in the NixOS manual (accessible by running ‘nixos-help’).

{ config, pkgs, inputs, stylix, lib, ... }:

let 
acermodule = config.boot.kernelPackages.callPackage ./../../pkgs/acer-rgb.nix {}; 
nitrosense = pkgs.callPackage ./../../pkgs/nitrosense.nix {inherit pkgs; };
cheatengine = pkgs.callPackage ./../../pkgs/cheatengine.nix {};
cpuid-fault-emulation = config.boot.kernelPackages.callPackage ./../../pkgs/hyprvisor.nix {};
in

{
  imports =
    [ # Include the results of the hardware scan.
      ./hardware-configuration.nix
    ];

  # Enables SystemD Bootloader.
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  # Enables Waydroid Support.
  virtualisation.waydroid.enable = true;
  networking.nftables.enable = true;

  # Enables NixLD to be able to run (some) regular binaries.
  programs.nix-ld.enable = true;
  hardware.graphics.enable32Bit = true;
  swapDevices = [{ device = "/var/lib/swapfile"; size = 16*1024; }];

  # Enables Appimage support.
  programs.appimage = {
  	enable = true;
  	binfmt = true;
  };

  # Use latest kernel.
  boot.kernelPackages = pkgs.linuxPackages_latest;
  
  # Enables my Acer RGB Keyboard to work properly.
  boot.extraModulePackages = [ acermodule cpuid-fault-emulation ];
  boot.kernelModules = [ "facer" "wmi" "sparse-keymap" "video" "cpuid-fault-emulation" ];
  
  # Enables Plymouth, and removes most boot messages.
  boot.plymouth.enable = true;
  boot.consoleLogLevel = 3;

  # Enables XDG Desktop Portals for permission fixes.
  xdg.portal = { 
  	enable = true;
	extraPortals = [ pkgs.xdg-desktop-portal-gtk ];
  };

  programs.artcraft = {
  	enable = true;
  	apps = [ "photocraft" "gridcraft" "wordcraft" "deckcraft" ];
  };

  # Default SOPS-nix setup for encryptions.
  # DO NOT try to hack it. 
  # Or try, you aren't getting much anyway you silly hacker :P
  sops.defaultSopsFile = ./../../secrets/secrets.yaml;
  sops.defaultSopsFormat = "yaml";
  sops.age.keyFile = "/home/ladyhayya/.config/sops/age/keys.txt"; 
  #sops.secrets = {
  #	"services/rclone/aurea" =  { };
  #	"services/rclone/aurora" = { };
  #};
  
  # Define your hostname.
  networking.hostName = "amaterasu";

  # Enable networking with Network Manager.
  networking.networkmanager.enable = true;

  # Enable Bluetooth
  hardware.bluetooth = {
    enable = true; # enables support for Bluetooth
    powerOnBoot = true; # powers up the default Bluetooth controller on boot
    settings = {
      General = {
        Privacy = "device";
        JustWorksRepairing = "always";
        Class = "0x000100";
      };
    };
  };
  
  # Enable X11 for compatibility reasons (and removes XTerm from it)
  services.xserver.enable = true;
  services.xserver.excludePackages = [ pkgs.xterm ];

  # Enables Pipewire for sound support.
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
  };

  # Enables Flakes and NH (This allows me to still have support for widgets)
  nix.settings.experimental-features = [ "nix-command" "flakes" ];
  programs.nh = {
    enable = true;
    flake = "/home/ladyhayya/.nix-desktop";
  };

  # Set your time zone.
  time.timeZone = "America/Fortaleza";

  # Removes the Documentation App (Idk why this is preinstalled anyway :P)
  documentation.nixos.enable = false;

  # Select internationalisation properties.
  i18n.defaultLocale = "pt_BR.UTF-8";

  i18n.extraLocaleSettings = {
    LC_ADDRESS = "pt_BR.UTF-8";
    LC_IDENTIFICATION = "pt_BR.UTF-8";
    LC_MEASUREMENT = "pt_BR.UTF-8";
    LC_MONETARY = "pt_BR.UTF-8";
    LC_NAME = "pt_BR.UTF-8";
    LC_NUMERIC = "pt_BR.UTF-8";
    LC_PAPER = "pt_BR.UTF-8";
    LC_TELEPHONE = "pt_BR.UTF-8";
    LC_TIME = "pt_BR.UTF-8";
  };

  # Configure keymap in X11
  services.xserver.xkb = {
    layout = "br";
    variant = "";
  };

  # Configure console keymap
  console.keyMap = "br-abnt2";

  # Enables the ZSH shell (configured later by Home Manager)
  programs.zsh.enable = true;

  # Define a user account. Don't forget to set a password with ‘passwd’.
  users.users.ladyhayya = {
    isNormalUser = true;
    description = "Lady Hayya";
    shell = pkgs.zsh;
    extraGroups = [ "networkmanager" "wheel" "libvirtd" "greeter" ];
    packages = [
	  nitrosense
	  pkgs.wl-clipboard
    ];
  };

  # Allow unfree packages
  nixpkgs.config.allowUnfree = true;

  # List packages installed in system profile. 
  # De-facto, this is a list of packages that 
  # A: Don't need a module or B: Are dependencies else something breaks wittout them. 
  environment.systemPackages = with pkgs; [
    (import inputs.creamlinux-installer { inherit pkgs; })
    (pkgs.callPackage ./../../pkgs/eglantine.nix { })
    inputs.nix-gaming.packages.${pkgs.stdenv.hostPlatform.system}.wine-discord-ipc-bridge
    inputs.catppuccinifier.packages.${pkgs.system}.cli
    dmidecode
    python3
    virtiofsd
    looking-glass-client
    libglvnd
    nautilus
    file-roller
    unrar
    p7zip
    xdg-utils
    sops
    libgpg-error
    nix-output-monitor
  ];

  # Enables the AccountDaemon.
  # Minor stuff... but it does allows me to declare my Profile Picture :P.
  services.accounts-daemon.enable = true;

  # Allow usage of Kitty as terminal in Nautilus
  programs.nautilus-open-any-terminal = {
  	enable = true;
  	terminal = "kitty";
  };
 
  # Enables GVFS to fix bugs on Nautilus.
  services.gvfs.enable = true;

  # Enables TLP and Upower for perfomance control.
  services.upower.enable = true;
  services.tlp = {
  	enable = true;
	pd.enable = true;
	settings = {
    	CPU_SCALING_GOVERNOR_ON_AC = "performance";
    	CPU_SCALING_GOVERNOR_ON_BAT = "powersave";
	};
  };

  # Enable the OpenSSH daemon.
  # services.openssh.enable = true;

  # Enable QEMU/KVM and Virt-Manager. Disabled right now due to a bug :(
  virtualisation.libvirtd = {
    enable = true;
    #qemu.vhostUserPackages = with pkgs; [
    #virtiofsd
    #];
    #qemu.verbatimConfig = ''
    #  namespaces = []
    #  cgroup_device_acl = [
    #    "/dev/null", "/dev/full", "/dev/zero",
    #    "/dev/random", "/dev/urandom",
    #    "/dev/ptmx", "/dev/kvm", "/dev/kqemu",
    #    "/dev/rtc","/dev/hpet", "/dev/vfio/vfio",
    #    "/dev/kvmfr0"
    #  ]
    #'';
    onBoot = "start";
  };
  programs.virt-manager.enable = true;

  # Enables Podman for Distrobox
  virtualisation.podman = {
        enable = true;
  	dockerCompat = true;
  };

  # Enables Niri (Unstable) + DankMaterialGreeter
  programs.niri.enable = true;
  programs.niri.package = pkgs.niri-unstable;
  
  # Configures some overlays to Nixpkgs from my flakes.
  nixpkgs.overlays = [ 
  	inputs.niri.overlays.niri 
  	inputs.nix-vscode-extensions.overlays.default
    	#( final: prev: {
      	#	openldap = prev.openldap.overrideAttrs {
        #	doCheck = !prev.stdenv.hostPlatform.isi686;
      	#};
    	#})
  ];

  # Enables NextDNS and configures the profile.
  #services.nextdns = {
  #  enable = true;
  #  arguments = [ "-profile" "4a18bf" "-cache-size" "10MB" ];
  #};

  # Setups a script to automate NextDNS activation.
  #systemd.services.nextdns-activate = {
   # script = ''
    #  /run/current-system/sw/bin/nextdns activate
    #'';
    #after = [ "nextdns.service" ];
    #wantedBy = [ "multi-user.target" ];
  #};

  # Enables DankMaterialGreeter as a frontend for GreetD.
  programs.dms-greeter = {
    enable = true;
    compositor.name = "niri";
    configHome = "/home/ladyhayya";
    configFiles = [
      "/home/ladyhayya/.config/DankMaterialShell/"
    ];
    # Save the logs to a file
    logs = {
     save = true; 
     path = "/tmp/dms-greeter.log";
    };
  };

  # Enables Stylix for a unified theming for (pretty much) all apps.
  stylix = {
     enable = true;
     base16Scheme = "${pkgs.base16-schemes}/share/themes/gruvbox-dark-hard.yaml";
     # Sets up my cursor theme for all theming engines.
     cursor = {
	    name = "Capitaine Cursors (Gruvbox)";
	    package = pkgs.capitaine-cursors-themed;
	    size = 20;
     };
     icons  = {
	    enable = true;
	    package = pkgs.gruvbox-plus-icons;
	    dark = "Gruvbox-Plus-Dark";
     };
     # Sets my wallpaper using WPaperD :P
     image = ./../../modules/home-manager/assets/gruvyy.png;
     polarity = "dark";
     enableReleaseChecks = false;
  };

  # Disables the firewall altogether.
  networking.firewall = {
        enable = false;
  };

  # Replaces the (broken) Niri-Flake polkit with a functional Gnome Polkit.
  systemd.user.services.niri-flake-polkit.enable = false;
  security.polkit.enable = true;
  systemd.user.services.polkit-gnome-authentication-agent-1 = {
  description = "polkit-gnome-authentication-agent-1";
  wantedBy = [ "graphical-session.target" ];
  wants = [ "graphical-session.target" ];
  after = [ "graphical-session.target" ];
  serviceConfig = {
    Type = "simple";
    ExecStart = "${pkgs.polkit_gnome}/libexec/polkit-gnome-authentication-agent-1";
    Restart = "on-failure";
    RestartSec = 1;
    TimeoutStopSec = 10;
  };
  };
  
  # This value determines the NixOS release from which the default
  # settings for stateful data, like file locations and database versions
  # on your system were taken. It‘s perfectly fine and recommended to leave
  # this value at the release version of the first install of this system.
  # Before changing this value read the documentation for this option
  # (e.g. man configuration.nix or on https://nixos.org/nixos/options.html).
  system.stateVersion = "26.11"; # Did you read the comment?

}
