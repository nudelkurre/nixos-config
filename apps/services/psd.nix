{ ... }:
{
    services.psd = {
        backupLimit = 5;
        browsers = [
            "chromium"
            "firefox"
        ];
        enable = false;
        resyncTimer = "1h";
        useBackup = true;
    };
}
