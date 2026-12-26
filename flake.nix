{
  description = "SendToKodi — Kodi add-on to play links with yt-dlp";

  # Pinned to a 26.05 revision for reproducibility; consumers can override it.
  inputs.nixpkgs.url = "github:NixOS/nixpkgs/cd4ea8d57de16f4810bc5f14207bac45fbf19f67";

  outputs = { self, nixpkgs }:
    let
      systems = [ "x86_64-linux" "aarch64-linux" ];
      forEachSystem = f: nixpkgs.lib.genAttrs systems (system: f nixpkgs.legacyPackages.${system});
    in {
      packages = forEachSystem (pkgs:
        let
          # addon.xml carries a dev placeholder (100.0.0); align it with the tag.
          version = "0.12.0";

          # Dependencies match addon.xml: script.module.inputstreamhelper >= 0.4.2
          # and script.module.requests >= 2.31.0. Runtime resolution of yt-dlp and
          # Deno is left to the add-on, so downstream distributions can supply
          # their own binaries and settings.
          sendtokodi = pkgs.kodiPackages.buildKodiAddon {
            pname = "sendtokodi";
            namespace = "plugin.video.sendtokodi";
            inherit version;
            src = pkgs.lib.cleanSource ./.;

            propagatedBuildInputs = with pkgs.kodiPackages; [
              inputstreamhelper
              requests
            ];

            postPatch = ''
              sed -i 's/\(<addon [^>]*version="\)[^"]*/\1${version}/' addon.xml
            '';

            meta = {
              homepage = "https://github.com/firsttris/plugin.video.sendtokodi";
              description = "Play links from your browser, phone or a script with yt-dlp in Kodi";
              license = pkgs.lib.licenses.mit;
              platforms = pkgs.lib.platforms.linux;
            };
          };
        in {
          default = sendtokodi;
          kodi-with-sendtokodi = pkgs.kodi.withPackages (_: [ sendtokodi ]);
        });
    };
}
