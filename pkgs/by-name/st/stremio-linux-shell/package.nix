{
  lib,
  fetchurl,
  makeBinaryWrapper,
  nodejs,
  runCommand,
  stremio-linux-shell-unwrapped,
}:

let
  unwrapped = stremio-linux-shell-unwrapped;

  # Version should match `package.metadata.server.version` in `Cargo.toml`
  server = fetchurl (finalAttrs: {
    pname = "stremio-server";
    version = "4.23.0";
    url = "https://dl.strem.io/server/v${finalAttrs.version}/desktop/server.js";
    hash = "sha256-Cmnf2sbgiEW6w8M/6Jwl8UyMKZ2PK7J0RXZJWmDcQ+g=";
    meta = {
      license = lib.licenses.unfree;
      sourceProvenance = [ lib.sourceTypes.obfuscatedCode ];
    };
  });
in
runCommand "stremio-linux-shell-${unwrapped.version}" {
  pname = "stremio-linux-shell";
  inherit (unwrapped) version;

  strictDeps = true;
  __structuredAttrs = true;

  nativeBuildInputs = [ makeBinaryWrapper ];

  preferLocalBuild = true;

  meta = unwrapped.meta // {
    longDescription = ''
      Client for Stremio on Linux based on libadwaita, webkitgtk, and mpv.

      This wrapped package provides the unfree `server.js` to the stremio binary.
    '';
    license = lib.licenses.AND [
      unwrapped.meta.license
      server.meta.license
    ];
    priority = (unwrapped.meta.priority or lib.meta.defaultPriority) - 1;
  };
}
''
  # Node.js is required to run the server
  makeWrapper "${unwrapped}/bin/stremio" "$out/bin/stremio" \
    --prefix PATH : "${lib.makeBinPath [ nodejs ]}" \
    --prefix SERVER_PATH : "${server}"

  ln -s "${unwrapped}/share" "$out/share"
''
