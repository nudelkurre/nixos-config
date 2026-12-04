{ pkgs, lib, config, sharedSettings, ... }:
let
    capitalize =
        str:
        if str == "" then
            ""
        else
            lib.strings.toUpper (builtins.substring 0 1 str)
            + lib.strings.toLower (builtins.substring 1 (builtins.stringLength str - 1) str);
in
{
    config = lib.mkIf config.hasGui {
        programs = {
            regreet = {
                cursorTheme = {
                    name = "Afterglow-Recolored-Catppuccin-${capitalize config.theme.color.main}";
                    package = pkgs.afterglow-cursors-recolored.override {
                        themeVariants = [ "Catppuccin" ];
                        catppuccinColorVariants = [ (capitalize config.theme.color.main) ];
                    };
                };
                enable = true;
                font = {
                    name = "MonaspiceRn Nerd Font Mono";
                    size = 16;
                };
                settings = {
                    background = {
                        path = "/etc/greetd/regreet-horizontal-bg";
                        fit = "Cover";
                    };
                    commands = {
                        reboot = [
                            "systemctl"
                            "reboot"
                        ];
                        poweroff = [
                            "systemctl"
                            "poweroff"
                        ];
                    };
                    widget.clock = {
                        format = "%A %Y-%m-%d %H:%M:%S";
                        resolution = "500ms";
                        timezone = sharedSettings.timeZone;
                    };
                };
                theme = {
                    name = config.theme.gtk.name;
                    package = config.theme.gtk.package;
                };
            };
        };
        services = {
            greetd = {
                enable = true;
                settings = {
                    default_session =
                        let
                            outputs = lib.strings.concatStringsSep "\n" (
                                map (
                                    m:
                                    let
                                        resolution = "${toString m.width}x${toString m.height}@${toString m.refreshRate}Hz";
                                    in
                                    if m.name == config.monitors.primary then
                                        ''
                                            output "${m.name}" {
                                                pos 0 0
                                                resolution ${resolution}
                                                transform ${toString m.transform}
                                            }
                                        ''
                                    else
                                        ''
                                            output "${m.name}" {
                                                disable
                                                power on
                                            }
                                        ''
                                ) (config.monitors.outputs)
                            );
                            swayConfig = pkgs.writeText "greetd-sway-config" ''
                                exec "${config.programs.regreet.package}/bin/regreet; swaymsg exit"
                                ${outputs}
                            '';
                        in
                        {
                            command = "${config.programs.sway.package}/bin/sway --config ${swayConfig}";
                        };
                };
            };
        };
        systemd = {
            services = {
                regreet-random-bg = {
                    after = [ "basic.target" ];
                    before = [
                        "greetd.service"
                        "graphical.target"
                    ];
                    description = "Create link to random wallpaper";
                    serviceConfig = {
                        ExecStart = pkgs.writeShellScript "random-bg" ''
                            ln -sf $(find ${pkgs.mypkgs.wallpapers}/share/wallpapers/horizontal | grep -P '(png|jpg|jpeg)' | shuf -n 1) /etc/greetd/regreet-horizontal-bg
                            ln -sf $(find ${pkgs.mypkgs.wallpapers}/share/wallpapers/vertical | grep -P '(png|jpg|jpeg)' | shuf -n 1) /etc/greetd/regreet-vertical-bg
                        '';
                        ExecStop = pkgs.writeShellScript "clean-random-bg" ''
                            rm /etc/greetd/regreet-horizontal-bg
                            rm /etc/greetd/regreet-vertical-bg
                        '';
                        RemainAfterExit = "yes";
                        Type = "oneshot";
                    };
                    wantedBy = [ "multi-user.target" ];
                };
            };
        };
    };
}
