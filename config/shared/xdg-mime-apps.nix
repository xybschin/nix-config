{ ... }:
{
  # The apps themselves come from `desktop`.
  config.my.aspects."xdg-mime-apps".homeManager = { ... }: {
    home.shellAliases.open = "xdg-open";

    xdg.mime.enable = true;
    xdg.mimeApps = {
      enable = true;
      defaultApplications = {
        "application/pdf" = "org.pwmt.zathura.desktop";
        "image/png" = "feh.desktop";
        "image/jpeg" = "feh.desktop";
        "image/gif" = "feh.desktop";
        "video/mp4" = "vlc.desktop";
        "video/webm" = "vlc.desktop";
        "video/x-matroska" = "vlc.desktop";
        "audio/mpeg" = "vlc.desktop";
        "audio/ogg" = "vlc.desktop";
        "audio/flac" = "vlc.desktop";
        "text/html" = "brave-browser.desktop";
        "application/xhtml+xml" = "brave-browser.desktop";
        "x-scheme-handler/http" = "brave-browser.desktop";
        "x-scheme-handler/https" = "brave-browser.desktop";
        "inode/directory" = "org.gnome.Nautilus.desktop";
      };
    };
  };
}
