{lib, hasGui ? false, ...}:
{
    imports = [
        ./bootloader.nix
        ./fonts.nix
        ./nix-settings.nix
        ./systempackages.nix
        ./zram.nix
    ] ++ lib.optionals hasGui [
        ./login-manager.nix
        ./window-managers.nix
    ];
}