{
  config,
  lib,
  pkgs,
  ...
}:
let
  inherit (lib)
    mkIf
    mkEnableOption
    mkOption
    types
    ;

  quickConnectSpec =
    with types;
    submodule {
      options.rustdesk-id = mkOption {
        type = str;
        description = "The RustDesk ID for the quick connect target";
      };
    };

  mkDesktopEntry = name: { rustdesk-id, ... }: {
    name = "RustDesk - Connect to ${name}";
    genericName = "RustDesk";
    exec = "${pkgs.rustdesk-flutter}/bin/rustdesk --connect ${rustdesk-id}";
    icon = "rustdesk";
  };
in

{
  options.modules.packages.rustdesk-client = {
    enable = mkEnableOption "RustDesk (Client)";
    quick-connect = mkOption {
      type = with types; attrsOf quickConnectSpec;
      description = "Quick Connect Hosts";
    };
  };

  config = mkIf config.modules.packages.rustdesk-client.enable {
    environment.systemPackages = [ pkgs.rustdesk-flutter ];

    home-manager.users.face.xdg.desktopEntries = lib.mapAttrs' (name: qcDef: {
      name = "rustdesk-qc-${name}";
      value = (mkDesktopEntry name qcDef);
    }) config.modules.packages.rustdesk-client.quick-connect;

  };
}
