{
    lib,
    hasGui ? false,
    ...
}:
{
    imports = [
        ./cli-tools
        ./shared-apps.nix
    ]
    ++ lib.optionals hasGui [
        ./desktop
        ./services
        ./utils
        ./window-managers
    ];
}
