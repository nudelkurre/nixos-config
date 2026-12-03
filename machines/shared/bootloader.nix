{pkgs, config, ...}:
{
    boot = {
        loader = {
            efi = {
                canTouchEfiVariables = true;
            };
            systemd-boot = {
                configurationLimit = 10;
                editor = false;
                enable = true;
                memtest86 = {
                    enable = true;
                };
            };
            timeout = 0;
        };
        plymouth = {
            enable = true;
            theme = "catppuccin-${config.theme.variant}";
            themePackages = [
                (pkgs.catppuccin-plymouth.override {
                    variant = config.theme.variant;
                })
            ];
        };
    };
}