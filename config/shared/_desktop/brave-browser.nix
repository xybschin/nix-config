{ ... }:
{
  programs.brave = {
    enable = true;

    # AMD (fenris): VA-API hardware video decoding.
    commandLineArgs = [
      "--enable-features=VaapiVideoDecoder,VaapiVideoEncoder"
    ];

    extensions = [
      {
        id = "cjpalhdlnbpafiamejdnhcphjbkeiagm"; # uBlock Origin
      }
      {
        id = "dbepggeogbaibhgnhhndojpepiihcmeb"; # Vimium
      }
      {
        id = "aeblfdkhhhdcdjpifhhbdiojplfjncoa"; # 1Password
      }
    ];
  };
}
