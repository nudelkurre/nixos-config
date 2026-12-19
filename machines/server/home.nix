{
    pkgs,
    lib,
    config,
    osConfig,
    sharedSettings,
    ...
}:
{
    home = {
        homeDirectory = "/home/${sharedSettings.userName}";
        stateVersion = "23.05";
        username = "${sharedSettings.userName}";
    };

    nix = {
        gc = {
            automatic = osConfig.nix.gc.automatic;
            dates = osConfig.nix.gc.dates;
            options = osConfig.nix.gc.options;
        };
    };
}