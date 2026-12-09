{pkgs, ...}:
{
    home = {
        packages = with pkgs; [
            imv
            unstable.jellyfin-desktop
            jq
            lm_sensors
            mypkgs.freetube
            nemo-with-extensions
            pavucontrol
            protonup-qt
            python3
            qpwgraph
            seahorse
            unstable.vesktop
            virt-viewer
            wl-clipboard
            yt-dlp
        ];
    };
}