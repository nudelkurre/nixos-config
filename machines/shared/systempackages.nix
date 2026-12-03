{ pkgs, ... }:
{
    environment.systemPackages = with pkgs; [
        dnsutils
        file
        git
        libnotify
        libva-utils
        lm_sensors
        nano
        p7zip
        sops
        unrar
        unzip
        usbutils
        xdg-utils
        zip
    ];
}
