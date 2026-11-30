{
  config,
  lib,
  pkgs,
  ...
}:
{
  options.modules.packages.ghostty = {
    enable = lib.mkEnableOption "Ghostty";
  };

  config = lib.mkIf config.modules.packages.ghostty.enable {
    home-manager.users.face.programs.ghostty = {
      enable = true;
      enableBashIntegration = true;
      enableZshIntegration = true;
      installBatSyntax = true;
      installVimSyntax = true;
    };
  };
}
