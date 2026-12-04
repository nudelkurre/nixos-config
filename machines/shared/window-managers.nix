{
    pkgs,
    lib,
    config,
    ...
}:
{
    config = lib.mkIf config.hasGui {
        programs = {
            dconf = {
                enable = true;
            };
            mango = {
                enable = true;
            };
            niri = {
                enable = true;
            };
            sway = {
                enable = true;
                extraPackages = [ ];
            };
        };
        xdg = {
            portal = {
                config = {
                    common = {
                        default = [
                            "gtk"
                        ];
                    };
                };
                enable = true;
                extraPortals = [
                    pkgs.xdg-desktop-portal-gtk
                ];
            };
        };
    };
}
