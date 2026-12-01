{
  config,
  lib,
  pkgs,
  ...
}:
{
  options.modules.packages.hyprfm = {
    enable = lib.mkEnableOption "HyprFM";
  };

  config = lib.mkIf config.modules.packages.hyprfm.enable {
    environment.systemPackages = [
      pkgs.hyprfm

      # pkgs.gvfs
      pkgs.ffmpeg
      pkgs.exiftool
      # pkgs.gvfs-afc
      # pkgs.gvfs-gphoto2
      # pkgs.gvfs-mtp
      pkgs.usbmuxd
    ];


    services.gvfs.enable = true;
    services.gvfs.package = lib.mkForce pkgs.gnome.gvfs;
  };
}
