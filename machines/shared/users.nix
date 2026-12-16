{pkgs, config, sharedSettings, ...}:
{
    # Define a user account. Don't forget to set a password with ‘passwd’.
    users = {
        groups = {
            "${sharedSettings.userName}" = {
                gid = sharedSettings.groupId;
            };
        };
        mutableUsers = false;
        users = {
            "${sharedSettings.userName}" = {
                extraGroups = [
                    "wheel"
                    "video"
                    "docker"
                    "users"
                    "libvirtd"
                    "kvm"
                    "uinput"
                ]; # Enable ‘sudo’ for the user.
                group = "${sharedSettings.userName}";
                hashedPasswordFile = config.sops.secrets.userpassword.path;
                isNormalUser = true;
                openssh = {
                    authorizedKeys = {
                        keys = [
                            "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAINR2ebPO/4iDGgYVspsDFasjVIU7qVb6gh/tc/660go+"
                        ];
                    };
                };
                shell = pkgs.zsh;
            };
        };
    };
}