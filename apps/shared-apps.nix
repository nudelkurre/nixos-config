{pkgs, lib, hasGui, ...}:
{
    home = {
        packages = with pkgs; [
            jq
            lm_sensors
            python3
            yt-dlp
        ] ++ lib.optionals hasGui [
            imv
            mypkgs.freetube
            nemo-with-extensions
            pavucontrol
            protonup-qt
            qpwgraph
            seahorse
            unstable.jellyfin-desktop
            unstable.vesktop
            virt-viewer
            wl-clipboard
        ];
    };
}