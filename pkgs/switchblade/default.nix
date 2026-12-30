{
  lib,
  stdenv,
  fetchurl,
  dpkg,
  autoPatchelfHook,
  makeWrapper,
  cairo,
  curl,
  fontconfig,
  freetype,
  glib,
  harfbuzz,
  libpng,
  libxcb,
  libxkbcommon,
  vulkan-loader,
  wayland,
  wl-clipboard,
  wtype,
  xdg-utils,
}:

let
  metadata = builtins.fromJSON (builtins.readFile ./metadata.json);
in
stdenv.mkDerivation {
  pname = "switchblade";
  inherit (metadata) version;

  # The release .deb, not a source build: compiling Switchblade needs the
  # pinned Blood compiler and a static wgpu-native. `./update.sh` bumps this
  # from the stable channel's release manifest.
  src = fetchurl {
    inherit (metadata) url;
    inherit (metadata) hash;
  };

  nativeBuildInputs = [
    dpkg
    autoPatchelfHook
    makeWrapper
  ];

  buildInputs = [
    cairo
    fontconfig
    freetype
    harfbuzz
    libpng
    libxcb
    libxkbcommon
    stdenv.cc.cc.lib
    wayland
  ];

  # wgpu dlopens Vulkan. This puts it on the binary's rpath: LD_LIBRARY_PATH
  # would leak into every app the launcher starts.
  runtimeDependencies = [ vulkan-loader ];

  unpackPhase = ''
    runHook preUnpack
    dpkg-deb --extract $src .
    runHook postUnpack
  '';

  dontConfigure = true;
  dontBuild = true;

  installPhase = ''
    runHook preInstall

    install -Dm755 usr/bin/switchblade $out/bin/switchblade
    install -Dm644 usr/share/applications/switchblade.desktop \
      $out/share/applications/switchblade.desktop
    cp -R usr/share/icons $out/share/icons

    runHook postInstall
  '';

  # Clipboard, paste, HTTP and opening files all shell out. Suffixed, since
  # launched apps inherit this PATH.
  postFixup = ''
    wrapProgram $out/bin/switchblade \
      --suffix PATH : ${
        lib.makeBinPath [
          curl
          glib
          wl-clipboard
          wtype
          xdg-utils
        ]
      }
  '';

  meta = {
    description = "Small, sharp launcher for macOS and Linux";
    homepage = "https://anoma.ly/switchblade/";
    license = lib.licenses.mit;
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
    platforms = [ "x86_64-linux" ];
    mainProgram = "switchblade";
  };
}
