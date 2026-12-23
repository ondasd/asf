#!/bin/sh

cd ~
git clone https://github.com/ondasd/for-disko

git clone https://github.com/ondasd/disko-setup
lsblk -o NAME,SIZE,TYPE,FSTYPE,MOUNTPOINT,MODEL
echo "--------------------------------------------------------"
echo "!DEFAULT DISK-/dev/sda!"
echo "--------------------------------------------------------"
echo "Need to format the disk?"
read -p "y/n: " qwe
case $qwe in
    Y|YES|YE|YS|y|yes|ye|ys)
        read -rp "disk: " asd
        wipefs -a /dev/"$asd"
        sync
        ;;
    N|NO|n|no)
        echo "ok"
    ;;
    *)
        echo "try again"
esac
echo "change?"
read -p "yes/no: " answer
case $answer in
    Y|YES|YE|ye|yes|y)
        read -rp "disk: " refer
        cd ~/disko-setup
        sed -i "6s|.*|        device = \"/dev/$refer\";|" disko-conf.nix
        ;;
    N|NO|n|no)
        echo "good"
        ;;
    *)
        echo "try again"
        ;;        
esac
cp  ~/disko-setup/disko-conf.nix /tmp/Disko.nix
cd /tmp
nix --experimental-features "nix-command flakes" run github:nix-community/disko/latest -- --mode destroy,format,mount /tmp/disko.nix
echo "work?"
echo "yes/no"
read -p ":" otvet
case $otvet in
    YES|YE|Y|yes|ye|y)
        echo "nice"
        ;;
    NO|N|n|no)
        nix --experimental-features "nix-command flakes" run github:nix-community/disko/latest -- --mode destroy,format,mount /tmp/disko.nix
        ;;
    *)
        echo "try again"
        ;;
esac
lsblk -o NAME,SIZE,TYPE,FSTYPE,MOUNTPOINT,MODEL
mkdir -p /mnt/etc/nixos 
cp /tmp/Disko.nix /mnt/etc/nixos/disko.nix
cd /mnt/etc/nixos
nixos-generate-config --no-filesystems --root /mnt
cp ~/for-disko/configuration.nix /mnt/etc/nixos/configuration.nix
touch /mnt/etc/nixos/flake.nix
cp ~/for-disko/flake.nix /mnt/etc/nixos/flake.nix
cp ~/for-disko/home.nix /mnt/etc/nixos/home.nix
nixos-install
cp ~/for-disko/network.nix /mnt/etc/nixos/network.nix
cat << 'EOF' > /mnt/etc/nixos/configuration.nix
{ config, pkgs, lib, ... }:
 
{
  imports =
    [ 
      ./hardware-configuration.nix
      ./disko.nix 
      ./network.nix
    ];
  # Kernel
  boot.kernelPackages = pkgs.linuxPackages_latest;
  # Bootloader.
  boot.loader.limine.enable = true;
  # Hostname
  networking.hostName = "nixos";
  # Network
  networking = {
  networkmanager.enable = true;
  };
  # Time
  time.timeZone = "Europe/Moscow";
  # User
  users.users.adam = {
   isNormalUser = true;
   description = "adam";
   extraGroups = [ "networkmanager" "wheel" ];
  };
  # Package
  environment.systemPackages = with pkgs; [
   vim
   wget
   git
   firefox
   kitty
   fuzzel
   
  ];
  # Version
  system.stateVersion = "26.05";
  # Flake 
  nix.settings.experimental-features = [ "nix-command" "flakes" ];
  # Windows Manager
  programs.hyprland.enable = true;
  services.displayManager.ly = enable;
  # Unfree
  nixpkgs.config.allowUnfree = true;
  # Nvidia
  #hardware.graphics.enable = true;
  #services.xserver.videoDrivers = [ "nvidia" ];
  #hardware.nvidia = {
   #open = false;
   #modesetting.enable = true;
   #package = config.boot.kernelPackages.nvidiaPackages.stable;
  #};
  
}
EOF
nixos-rebuild switch
cd ~
rm -rf for-disko
rm -rf disko-setup
rm -rf asf
