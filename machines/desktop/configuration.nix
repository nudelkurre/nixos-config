{
    pkgs,
    config,
    sharedSettings,
    ...
}:
{
    boot = {
        blacklistedKernelModules = [
            "k10temp"
        ];
        extraModulePackages = with config.boot.kernelPackages; [
            v4l2loopback
            zenpower
        ];
        extraModprobeConfig = ''
            options v4l2loopback devices=1 video_nr=1 card_label="OBS CAM" exclusive_caps=1
        '';
        initrd = {
            luks = {
                devices = {
                    "encrypted" = {
                        device = "/dev/disk/by-label/encrypted";
                    };
                };
            };
            systemd = {
                enable = true;
            };
        };
        kernelParams = [
            "quiet"
        ];
    };

    console = {
        keyMap = "sv-latin1";
    };

    documentation = {
        doc = {
            enable = false;
        };
    };

    # System packages to install
    environment = {
        sessionVariables = {
            DRI_PRIME = "1";
        };
        systemPackages = with pkgs; [
            amdgpu_top
            headsetcontrol
            libnotify
        ];
    };

    fileSystems =
        let
            options = [
                "rw"
                "x-systemd.automount"
                "x-systemd.idle-timeout=600"
                "noauto"
            ];
        in
        {
            "/" = {
                device = "/dev/disk/by-label/ROOT";
                fsType = "ext4";
            };
            "/boot" = {
                device = "/dev/disk/by-label/BOOT";
                fsType = "vfat";
                options = [ "umask=0077" ];
            };
            "/mnt/docker-compose" = {
                device = "${sharedSettings.serverIP}:/nfs/docker/compose";
                fsType = "nfs4";
                options = options;
            };
            "/mnt/Manga" = {
                device = "${sharedSettings.serverIP}:/nfs/Manga";
                fsType = "nfs4";
                options = options;
            };
            "/mnt/Media" = {
                device = "${sharedSettings.serverIP}:/nfs/Media";
                fsType = "nfs4";
                options = options;
            };
            "/mnt/roms" = {
                device = "${sharedSettings.serverIP}:/nfs/ROMS";
                fsType = "nfs4";
                options = options;
            };
            "/home/emil/tmp" = {
                fsType = "tmpfs";
                options = [
                    "rw"
                    "size=10G"
                    "nodev"
                    "nosuid"
                    "noexec"
                    "uid=1000"
                    "gid=1000"
                ];
            };
        };


    hardware = {
        amdgpu = {
            initrd = {
                enable = true;
            };
            overdrive = {
                enable = true;
            };
        };
        bluetooth = {
            enable = true;
            powerOnBoot = true;
            settings = {
                General = {
                    Experimental = true;
                    ReverseServiceDiscovery = false;
                };
            };
        };
        firmware = [
            pkgs.linux-firmware
        ];
        # Hardware accelerating
        graphics = {
            enable = true;
            enable32Bit = true;
        };
        # Driver for drawing tablet
        opentabletdriver = {
            daemon = {
                enable = true;
            };
            enable = true;
        };
        uinput = {
            enable = true;
        };
        # Drivers for Xbox Series X|S controller
        xpadneo = {
            enable = true;
        };
    };

    # Select internationalisation properties.
    i18n = {
        defaultLocale = sharedSettings.locale;
    };

    monitors = {
        outputs = [
            {
                adaptive_sync = "on";
                bg_style = "fill";
                name = "DP-1";
                height = 1440;
                refreshRate = 144;
                transform = 0;
                width = 2560;
                workspaces = [
                    {
                        name = "1";
                    }
                    {
                        name = "2";
                        layout = "right_tile";
                    }
                    {
                        name = "3";
                    }
                    {
                        name = "4";
                    }
                    {
                        name = "5";
                    }
                ];
                x = 0;
                y = 480;
                wallpaper = "awww";
            }
            {
                adaptive_sync = "off";
                bg_style = "fill";
                name = "HDMI-A-1";
                height = 1080;
                refreshRate = 60;
                transform = 90;
                width = 1920;
                workspaces = [
                    {
                        name = "6";
                        layout = "scroller";
                    }
                    {
                        name = "7";
                        layout = "vertical_fair";
                    }
                    {
                        name = "8";
                    }
                    {
                        name = "9";
                    }
                    {
                        name = "10";
                    }
                ];
                x = 2560;
                y = 0;
                wallpaper = "awww";
            }
        ];
        primary = "DP-1";
    };

    # Network settings
    networking = {
        bridges = {
            br30 = {
                interfaces = [
                    "vlan30"
                ];
            };
        };
        enableIPv6 = sharedSettings.enableIPv6;
        firewall = {
            enable = true;
            allowedTCPPorts = [ ];
            allowedUDPPorts = [ ];
        };
        hostName = "desktop";
        interfaces = {
            vlan20 = {
                useDHCP = true;
            };
        };
        tempAddresses = if config.networking.enableIPv6 then "enabled" else "disabled";
        useDHCP = false;
        usePredictableInterfaceNames = false;
        vlans = {
            vlan20 = {
                id = 20;
                interface = "eth0";
            };
            vlan30 = {
                id = 30;
                interface = "eth0";
            };
        };
    };

    powerManagement = {
        enable = true;
        cpuFreqGovernor = "performance";
    };

    # Programs to enable
    programs = {
        dconf = {
            enable = true;
        };
        gamemode = {
            enable = true;
        };
        gamescope = {
            enable = true;
            args = [
                "--output-height 1440" # Monitor resolution
                "--nested-height 1440" # Game Resolution
                "--scaler integer"
                "--fullscreen"
                "--filter fsr"
                "--force-grab-cursor"
            ];
        };
        gnupg = {
            agent = {
                enable = true;
                enableSSHSupport = true;
            };
        };
        localsend = {
            enable = true;
            openFirewall = true;
        };
        mango = {
            enable = true;
        };
        niri = {
            enable = true;
        };
        steam = {
            enable = true;
        };
        sway = {
            enable = true;
            extraPackages = [ ];
        };
        virt-manager = {
            enable = true;
        };
        zsh = {
            enable = true;
        };
    };

    # Settings used for polkit
    security = {
        pam = {
            services = {
                gtklock = {
                    u2f = {
                        enable = false;
                    };
                };
                greetd = {
                    u2f = {
                        enable = false;
                    };
                };
                login = {
                    u2f = {
                        enable = true;
                    };
                };
                sudo = {
                    u2f = {
                        enable = true;
                    };
                };
                swaylock = { };
            };
            u2f = {
                enable = true;
                settings = {
                    authfile = sharedSettings.u2f.authFile;
                    cue = true;
                    interactive = false;
                    origin = sharedSettings.u2f.origin;
                };
            };
        };
        polkit = {
            enable = true;
        };
        rtkit = {
            enable = true;
        };
    };

    # Settings for system services
    services = {
        dbus = {
            enable = true;
            packages = [
                pkgs.gcr
            ];
        };
        flatpak = {
            enable = true;
        };
        fwupd = {
            enable = false;
        };
        gnome = {
            gnome-keyring = {
                enable = true;
            };
        };
        gvfs = {
            enable = true;
        };
        lact = {
            enable = true;
        };
        logind = {
            settings = {
                Login = {
                    HandleHibernateKey = "ignore";
                    HandleHibernateKeyLongPress = "ignore";
                    HandlePowerKey = "ignore";
                    HandlePowerKeyLongPress = "ignore";
                    HandleRebootKey = "ignore";
                    HandleRebootKeyLongPress = "ignore";
                    HandleSuspendKey = "ignore";
                    HandleSuspendKeyLongPress = "ignore";
                };
            };
        };
        pcscd = {
            enable = true;
        };
        pipewire = {
            alsa = {
                enable = false;
                support32Bit = false;
            };
            enable = true;
            extraConfig = {
                pipewire = {
                    "91-null-sinks" = {
                        "context.objects" = [
                            {
                                factory = "adapter";
                                args = {
                                    "factory.name" = "support.null-audio-sink";
                                    "node.name" = "Null Input";
                                    "node.description" = "Null Input";
                                    "media.class" = "Audio/Source/Virtual";
                                    "audio.position" = "FL,FR";
                                };
                            }
                        ];
                    };
                };
            };
            pulse = {
                enable = true;
            };
            wireplumber = {
                extraConfig = {
                    "10-no-pause-on-sink-removal" = {
                        "wireplumber.settings" = {
                            "linking.pause-playback" = false;
                        };
                    };
                };
            };
        };
        sunshine = {
            applications = {
                apps = [
                    {
                        image-path = "desktop.png";
                        name = "Desktop";
                    }
                    {
                        auto-detach = true;
                        cmd = "${pkgs.heroic}/bin/heroic --console";
                        elevated = false;
                        exclude-global-prep-cmd = false;
                        exit-timeout = 5;
                        image-path = "${pkgs.fetchurl {
                            url = "https://cdn2.steamgriddb.com/grid/e022cb640ae8809689b66b0eb6464305.png";
                            hash = "sha256-S5FmpmHLK7tp0ikBq4D8Si1VjdzrKhdDhH1SuIZeDzo=";
                        }}";
                        name = "Heroic Game Launcher";
                        output = "";
                        wait-all = true;
                    }
                    {
                        auto-detach = true;
                        cmd = "${pkgs.pcsx2}/bin/pcsx2-qt -bigpicture -fullscreen";
                        elevated = false;
                        exclude-global-prep-cmd = false;
                        exit-timeout = 5;
                        image-path = "${pkgs.fetchurl {
                            url = "https://cdn2.steamgriddb.com/grid/96418198105e16f6674bf6d045180afc.png";
                            hash = "sha256-Vcp2NQsPbIqB83AwoCCJoRCyFBS+OyvixDWhT7oyc18=";
                        }}";
                        name = "PCSX2";
                        output = "";
                        wait-all = true;
                    }
                    {
                        auto-detach = true;
                        cmd = "${pkgs.ppsspp-sdl}/bin/ppsspp";
                        elevated = false;
                        exclude-global-prep-cmd = false;
                        exit-timeout = 5;
                        image-path = "${pkgs.fetchurl {
                            url = "https://cdn2.steamgriddb.com/grid/cf476046d346e8091393001a40a523dc.png";
                            hash = "sha256-kRSprQGxwambuxGyUhuFhKEMrO6+padfXdAh7xrOYmg=";
                        }}";
                        name = "PPSSPP";
                        output = "";
                        wait-all = true;
                    }
                    {
                        detached = [
                            "setsid ${config.programs.steam.package}/bin/steam steam://open/bigpicture"
                        ];
                        image-path = "${pkgs.fetchurl {
                            url = "https://cdn2.steamgriddb.com/grid/39c2966989c4f0091a99eef7f1d09c09.png";
                            hash = "sha256-YZmRA0mMU6Ez6PxskyNasCspGRMeduh+L7JzZ5NQE6I=";
                        }}";
                        name = "Steam Big Picture";
                        prep-cmd = [
                            {
                                do = "";
                                undo = "setsid ${config.programs.steam.package}/bin/steam steam://close/bigpicture";
                            }
                        ];
                    }
                ];
                env = {
                    PATH = "$(PATH):$(HOME)/.local/bin";
                };
            };
            enable = true;
            autoStart = true;
            openFirewall = true;
            settings = {
                # General
                min_log_level = 2;
                system_tray = "disabled";
                # Network
                bind_address = "0.0.0.0";
                origin_web_ui_allowed = "pc";
                wan_encryption_mode = 2;
                # Advanced
                capture = "wlr";
                encoder = "vaapi";
            };
        };
        udev = {
            enable = true;
            packages = [
                pkgs.headsetcontrol
            ];
        };
        udisks2 = {
            enable = true;
        };
        upower = {
            enable = true;
        };
        xserver = {
            displayManager = {
                lightdm.enable = false;
            };
            enable = false;
            videoDrivers = [ "amdgpu" ];
        };
    };

    sops = {
        age = {
            generateKey = true;
            keyFile = "/home/${sharedSettings.userName}/.config/sops/age/keys.txt";
            sshKeyPaths = [ "/home/${sharedSettings.userName}/.ssh/id_ed25519" ];
        };

        defaultSopsFile = ../../secrets/desktop.yaml;
        defaultSopsFormat = "yaml";

        secrets = { };
    };

    system = {
        # This value determines the NixOS release from which the default
        # settings for stateful data, like file locations and database versions
        # on your system were taken. It's perfectly fine and recommended to leave
        # this value at the release version of the first install of this system.
        # Before changing this value read the documentation for this option
        # (e.g. man configuration.nix or on https://nixos.org/nixos/options.html).
        stateVersion = "23.05"; # Did you read the comment?
    };

    systemd = {
        services = {
            nix-gc = {
                serviceConfig = {
                    ExecStartPost = "/run/current-system/bin/switch-to-configuration boot";
                };
            };
        };
        settings = {
            Manager = {
                DefaultTimeoutStopSec = "10s";
            };
        };
        # Settings to get polkit working
        user = {
            services = {
                polkit-mate-authentication-agent-1 = {
                    after = [ "graphical-session.target" ];
                    description = "polkit-mate-authentication-agent-1";
                    serviceConfig = {
                        ExecStart = "${pkgs.mate-polkit}/libexec/polkit-mate-authentication-agent-1";
                        Restart = "on-failure";
                        RestartSec = 1;
                        TimeoutStopSec = 10;
                        Type = "simple";
                    };
                    wantedBy = [ "graphical-session.target" ];
                    wants = [ "graphical-session.target" ];
                };
                xdg-desktop-portal-wlr = {
                    path = with pkgs; [
                        fuzzel
                        slurp
                    ];
                };
            };
        };
    };

    theme = {
        color = {
            main = "pink";
            secondary = "sky";
        };
        gtk = {
            size = "compact";
        };
        variant = "frappe";
    };

    # Set your time zone.
    time = {
        timeZone = sharedSettings.timeZone;
    };

    # Define a user account. Don't forget to set a password with ‘passwd’.
    users = {
        groups = {
            "${sharedSettings.userName}" = {
                gid = sharedSettings.groupId;
            };
        };
        users = {
            "${sharedSettings.userName}" = {
                extraGroups = [
                    "wheel"
                    "video"
                    "docker"
                    "users"
                    "libvirtd"
                    "kvm"
                    "adbusers"
                    "uinput"
                ]; # Enable ‘sudo’ for the user.
                group = "${sharedSettings.userName}";
                isNormalUser = true;
                shell = pkgs.zsh;
            };
        };
    };

    virtualisation = {
        docker = {
            enable = false;
            rootless = {
                daemon = {
                    settings = {
                        dns = [
                            "1.1.1.1"
                            "1.0.0.1"
                        ];
                    };
                };
                enable = true;
                setSocketVariable = true;
            };
        };
        libvirtd = {
            enable = true;
            qemu = {
                vhostUserPackages = [
                    pkgs.virtiofsd
                ];
            };
        };
        spiceUSBRedirection = {
            enable = true;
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

    # Settings for zRam
    zramSwap = {
        enable = true;
        memoryPercent = 75;
    };
}
