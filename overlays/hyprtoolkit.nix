final: prev: {
  hyprtoolkit = prev.hyprtoolkit.overrideAttrs (old: {
    buildInputs = (old.buildInputs or [ ]) ++ [ final.wayland ];
  });

  xdg-desktop-portal-hyprland = prev.xdg-desktop-portal-hyprland.overrideAttrs (old: {
    buildInputs = (old.buildInputs or [ ]) ++ [ final.wayland ];
  });
}
