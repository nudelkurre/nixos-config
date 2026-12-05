{ config, osConfig, pkgs, sharedSettings, ... }:
let
    inherit (config.lib.formats.rasi) mkLiteral;
    variant = osConfig.theme.variant;
    text-color = sharedSettings.colors."${variant}".text;
    base-color = sharedSettings.colors."${variant}".base;
    main-color = sharedSettings.colors."${variant}"."${osConfig.theme.color.main}";
    overlay-color = sharedSettings.colors."${variant}".overlay0;
in
{
    programs.rofi = {
        enable = true;
        settings = {
            cycle = true;
            disable-history = mkLiteral "true";
            drun-display-format = "{name}";
            drun-match-fields = "name,categories";
            fixed-num-lines = mkLiteral "false";
            hover-select = mkLiteral "false";
            icon-theme = "${config.gtk.iconTheme.name}";
            location = 0;
            modes = [ "drun" ];
            scroll-method = mkLiteral "1";
            show-icons = mkLiteral "true";
            sort = mkLiteral "true";
            sorting-method = "fzf";
            terminal = "kitty";
        };
        package = pkgs.rofi.override {
            rofi-unwrapped = pkgs.rofi-unwrapped.overrideAttrs (old: {
                postInstall = (old.postInstall or "") + ''
                    mkdir -p $out/share/applications

                    cat > $out/share/applications/rofi.desktop <<'EOF'
                    [Desktop Entry]
                    Encoding=UTF-8
                    Version=1.0
                    Type=Application
                    Terminal=false
                    Exec=rofi -show
                    Name=Rofi
                    Icon=rofi
                    NoDisplay=true
                    EOF

                    cat > $out/share/applications/rofi-theme-selector.desktop <<'EOF'
                    [Desktop Entry]
                    Encoding=UTF-8
                    Version=1.0
                    Type=Application
                    Terminal=false
                    Exec=rofi-theme-selector
                    Name=Rofi Theme Selector
                    Icon=rofi
                    NoDisplay=true
                    EOF
                '';
            });
        };
        theme = {
            "*" = {
                background-color = mkLiteral "transparent";
            };
            "element" = {
                margin = mkLiteral "2px 5px 2px 5px";
                padding = mkLiteral "10px 4px 10px 10px";
                children = mkLiteral "[element-icon, element-text]";
                orientation = mkLiteral "horizontal";
            };
            "element-icon" = {
                size = mkLiteral "32px";
            };
            "element-text" = {
                font = "${config.fonts.name} Bold ${toString config.fonts.size}";
                text-color = mkLiteral text-color;
                vertical-align = mkLiteral "0.5";
            };
            "element.normal.normal, element.alternate.normal, element.normal.urgent, element.alternate.urgent, element.normal.active, element.alternate.active" =
                {
                    background-color = mkLiteral "${base-color}00";
                };
            "element.selected.normal, element.selected.urgent, element.selected.active" = {
                background-color = mkLiteral "${overlay-color}d9";
                border = mkLiteral "2px";
                border-color = mkLiteral "${main-color}";
                border-radius = mkLiteral "${toString config.desktop.corner-radius}px";
            };
            "entry" = {
                font = "${config.fonts.name} Bold ${toString (config.fonts.size * 2)}";
                placeholder = "Program";
                placeholder-color = mkLiteral text-color;
                text-color = mkLiteral text-color;
            };
            "inputbar" = {
                background-color = mkLiteral "${overlay-color}d9";
                border-radius = mkLiteral "${toString config.desktop.corner-radius}px";
                children = mkLiteral "[entry]";
                margin = mkLiteral "10px";
                padding = mkLiteral "10px 4px 10px 10px";
                text-color = mkLiteral text-color;
            };
            "listview" = {
                lines = mkLiteral "5";
                scrollbar = mkLiteral "false";
                padding = mkLiteral "10px";
                require-input = mkLiteral "true";
            };
            "prompt" = {
                text-color = mkLiteral text-color;
            };
            "window" = {
                background-color = mkLiteral "${base-color}cc";
                border = mkLiteral "2px";
                border-color = mkLiteral "${main-color}";
                border-radius = mkLiteral "${toString config.desktop.corner-radius}px";
                margin = mkLiteral "${toString (config.desktop.gaps * 4)}px";
                width = mkLiteral "700px";
            };
        };
    };
}
