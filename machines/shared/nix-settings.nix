{ ... }:
{
    # Set expreimental flags to use flakes
    nix = {
        gc = {
            automatic = true;
            dates = "daily";
            options = "--delete-older-than 3d";
        };
        optimise = {
            automatic = true;
            dates = "daily";
        };
        settings = {
            experimental-features = [
                "nix-command"
                "flakes"
            ];
            substituters = [
                "https://cache.nixos.org/"
                "https://nix-community.cachix.org"
            ];
            trusted-public-keys = [
                "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
            ];
            keep-derivations = true;
            keep-outputs = true;
        };
    };

    nixpkgs = {
        config = {
            allowUnfree = true;
        };
    };
    systemd = {
        services = {
            nix-gc = {
                serviceConfig = {
                    ExecStartPost = "/run/current-system/bin/switch-to-configuration boot";
                };
            };
        };
    };
}