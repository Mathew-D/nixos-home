{ config, pkgs, lib, ... }:

#let
#  localIshFirmware = /etc/nixos/local-firmware/ishS_MEU_aligned.bin;
#  hasLocalIshFirmware = builtins.pathExists localIshFirmware;

#  ish-fw = if hasLocalIshFirmware then pkgs.runCommand "intel-ish-firmware" { src = localIshFirmware; } ''
#    install -Dm644 "$src" \
#      $out/lib/firmware/intel/ish/ish_lnlm.bin
#  '' else null;
#in

{
  imports = [
    ../../base.nix
    ./hardware-configuration.nix
    ../../users/school.nix
  ];

  networking.hostName = "laptop";
  #services.fprintd.enable = true;
  # Run fprintd for Noctalia lockscreen fingerprint support without
  # enabling pam_fprintd across all PAM services.
  services.dbus.packages = [ pkgs.fprintd ];
  systemd.packages = [ pkgs.fprintd ];
  services.thermald.enable = true;
  services.logind.settings.Login = {
    # Ignore false hall-sensor triggers from the magnetic pen attachment.
    HandleLidSwitch = "ignore";
    HandleLidSwitchExternalPower = "ignore";
    HandleLidSwitchDocked = "ignore";
  };

#  hardware.enableAllFirmware = true;

#  warnings = lib.optional (!hasLocalIshFirmware) ''
#    Intel ISH firmware not found at ${toString localIshFirmware}. Place the blob there to enable it on laptop.
#  '';

#  hardware.firmware = lib.optional hasLocalIshFirmware ish-fw;
hardware.firmware = [
    (pkgs.callPackage ../../home/modules/intel-ish-firmware.nix {})
  ];
swapDevices = [
    {
      device = "/swapfile";
      size = 32 * 1024;
    }
  ];

  environment.systemPackages = with pkgs; [
    fprintd
    iio-sensor-proxy
  ];

  home-manager.extraSpecialArgs = {
    hmHost = "laptop";
  };

  home-manager.users.school = {
    imports = [ ../../home/school.nix ];
  };
}
