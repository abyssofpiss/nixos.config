{ config, pkgs, ... }:

{
  imports = [ 
    ./hardware-configuration.nix
  ];

  # --- 1. BOOT & KERNEL (Ryzen Performance Fixes) ---
  # amd_pstate=active is the modern driver for Ryzen 5000 series
  boot.kernelParams = [ "amd_pstate=active" ];
  boot.loader.systemd-boot.enable = false;
  #added grub down here no need for systemd cuz i want my login to look pretty
  boot.loader.grub = {
    enable = true;
    device = "nodev";
    efiSupport = true;
    useOSProber = true;
};  
  boot.loader.timeout = 5;
  boot.loader.efi.canTouchEfiVariables = true;
  
  # Microcode updates for CPU stability/security
  hardware.cpu.amd.updateMicrocode = true;

  # --- 2. NETWORKING & LOCALIZATION (Malaysia) ---
  networking.hostName = "nixos"; 
  networking.networkmanager.enable = true;

  time.timeZone = "Asia/Kuala_Lumpur";
  # Fix Windows/Linux dual-boot clock conflict
  time.hardwareClockInLocalTime = false;
  
  services.timesyncd.enable = true; 

  i18n.defaultLocale = "en_US.UTF-8";
  i18n.supportedLocales = [ "en_US.UTF-8/UTF-8" ];
  i18n.extraLocaleSettings = {
    LC_ADDRESS = "en_US.UTF-8";
    LC_IDENTIFICATION = "en_US.UTF-8";
    LC_MEASUREMENT = "en_US.UTF-8";
    LC_MONETARY = "en_US.UTF-8";
    LC_NAME = "en_US.UTF-8";
    LC_NUMERIC = "en_US.UTF-8";
    LC_PAPER = "en_US.UTF-8";
    LC_TELEPHONE = "en_US.UTF-8";
    LC_TIME = "en_US.UTF-8";
  };
  # --- 3. HARDWARE, GRAPHICS & POWER ---
  services.power-profiles-daemon.enable = false; # Add this line to fix the conflict
  # HP Battery/BIOS health updates
  services.fwupd.enable = true;
  
  # Ryzen 5500U Power Management (Better battery life)
  services.auto-cpufreq.enable = true;
  powerManagement.enable = true;

  # --- 4. DESKTOP & AUDIO ---
  services.xserver.enable = true;
  services.displayManager.sddm.enable = true;
  services.desktopManager.plasma6.enable = true;
  
  # PipeWire Audio
  services.pulseaudio.enable = false;
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
  };

  # --- 5. USER ACCOUNT & PERMISSIONS ---
  users.users.abyss = {
    isNormalUser = true;
    description = "abyss";
    extraGroups = [ "networkmanager" "wheel" "video" ];
    packages = with pkgs; [
      kdePackages.kate
    ];
  };

  # --- 6. SOFTWARE & APPS ---
  nixpkgs.config.allowUnfree = true;

  # Enable Steam correctly (fixes firewall and drivers)
  programs.steam.enable = true;
  programs.firefox.enable = true;
  
  # Flatpak (for Zen browser and others)
  services.flatpak.enable = true;
  services.printing.enable = true;

  # This tells the system to look for desktop files and icons in Flatpak folders
  environment.extraOutputsToInstall = [ "icons" ];

  # Fix for Flatpak icons and desktop entries
  environment.sessionVariables = {
    XDG_DATA_DIRS = [
      "/var/lib/flatpak/exports/share"
      "/home/abyss/.local/share/flatpak/exports/share"
      "$XDG_DATA_DIRS" # This keeps the existing paths too
    ];
  };

  environment.systemPackages = with pkgs; [
    # Essentials
    vim
    wget
    git
    btop
    fastfetch
    efibootmgr
    
    # Browsers & Security
    protonvpn-gui
    bitwarden-desktop
    
    # Media & Utility
    vlc
  ];

  # --- 7. SYSTEM STATE ---
  # NOTE: Keep this at the version you originally installed (likely 24.11).
  # Do not set it to 25.11 unless you are from the future!
  system.stateVersion = "24.11"; 
}
