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

    xdg = {
        binHome = "${config.home.homeDirectory}/.local/bin";
        enable = true;
        localBinInPath = true;
        userDirs = {
            createDirectories = true;
            enable = true;
            setSessionVariables = false;
        };
    };
}