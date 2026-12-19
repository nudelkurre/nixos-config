{ lib, ... }:
{
    programs.bash = {
        bashrcExtra =
            let
                early = lib.mkOrder 500 ''
                    PS1="\[\e[1;32m\][\u@\h:\w]\$\[\e[0m\] "
                '';
            in
            lib.mkMerge [
                early
            ];
        enable = true;
        enableCompletion = true;
        historyControl = [ "ignoredups" ];
        historyIgnore = [
            "ls"
            "cd"
            "git"
            "sway"
            "Hyprland"
            "nix"
        ];
        sessionVariables = {

        };
        shellAliases = {
            mv = "mv -v";
            cp = "cp -v";
        };
    };
}
