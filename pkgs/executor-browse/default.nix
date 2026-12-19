{
  fetchurl,
  lib,
  stdenv,
  patchelf,
  makeWrapper,
  makeDesktopItem,
  copyDesktopItems,

  glib,
  fontconfig,
  freetype,
  pango,
  cairo,
  libx11,
  libxi,
  atk,
  nss,
  nspr,
  libxcursor,
  libxext,
  libxfixes,
  libxrender,
  libxscrnsaver,
  libxcomposite,
  libxcb,
  alsa-lib,
  libxdamage,
  libxtst,
  libxrandr,
  libxshmfence,
  expat,
  cups,
  dbus,
  gtk3,
  gtk4,
  gdk-pixbuf,
  gcc-unwrapped,
  at-spi2-atk,
  at-spi2-core,
  libkrb5,
  libdrm,
  libglvnd,
  libgbm,
  libxkbcommon,
  pipewire,
  wayland,
  vulkan-loader,

  coreutils,
  commandLineArgs ? "",
  systemd,
  libexif,
  pciutils,
  liberation_ttf,
  curl,
  util-linux,
  xdg-utils,
  wget,
  flac,
  harfbuzz,
  icu,
  libpng,
  libopus,
  snappy,
  speechd-minimal,
  bzip2,
  libcap,

  pulseSupport ? true,
  libpulseaudio,

  gsettings-desktop-schemas,
  adwaita-icon-theme,

  libvaSupport ? true,
  libva,

  addDriverRunpath,
}:

let
  metadata = builtins.fromJSON (builtins.readFile ./metadata.json);

  opusWithCustomModes = libopus.override { withCustomModes = true; };

  deps = [
    alsa-lib
    at-spi2-atk
    at-spi2-core
    atk
    bzip2
    cairo
    coreutils
    cups
    curl
    dbus
    expat
    flac
    fontconfig
    freetype
    gcc-unwrapped.lib
    gdk-pixbuf
    glib
    harfbuzz
    icu
    libcap
    libdrm
    liberation_ttf
    libexif
    libglvnd
    libkrb5
    libpng
    libx11
    libxcb
    libxcomposite
    libxcursor
    libxdamage
    libxext
    libxfixes
    libxkbcommon
    libxrandr
    libxrender
    libxscrnsaver
    libxshmfence
    libxtst
    libgbm
    nspr
    nss
    opusWithCustomModes
    pango
    pciutils
    pipewire
    snappy
    speechd-minimal
    systemd
    util-linux
    vulkan-loader
    wayland
    wget
  ]
  ++ lib.optional pulseSupport libpulseaudio
  ++ lib.optional libvaSupport libva
  ++ [
    gtk3
    gtk4
  ];
in
stdenv.mkDerivation {
  pname = "executor-browse";
  inherit (metadata) version;

  src = fetchurl {
    inherit (metadata) url hash;
  };

  nativeBuildInputs = [
    patchelf
    makeWrapper
    copyDesktopItems
  ];

  buildInputs = [
    gsettings-desktop-schemas
    glib
    gtk3
    gtk4
    adwaita-icon-theme
  ];

  desktopItems = [
    (makeDesktopItem {
      name = "executor-browse";
      desktopName = "Executor Browse";
      comment = "Sync your tabs, bookmarks, and logins across devices";
      exec = "squishy %U";
      icon = "executor-browse";
      categories = [
        "Network"
        "WebBrowser"
      ];
      mimeTypes = [
        "text/html"
        "text/xml"
        "application/xhtml+xml"
        "x-scheme-handler/http"
        "x-scheme-handler/https"
      ];
      startupWMClass = "squishy";
    })
  ];

  rpath = lib.makeLibraryPath deps + ":" + lib.makeSearchPathOutput "lib" "lib64" deps;
  binpath = lib.makeBinPath deps;

  installPhase = ''
    runHook preInstall

    appdir="$out/share/executor-browse"
    mkdir -p "$out/bin" "$appdir" "$out/share/icons/hicolor/scalable/apps"
    cp -a ./* "$appdir/"

    rm -f "$appdir/libvulkan.so.1"
    ln -s -t "$appdir" "${lib.getLib vulkan-loader}/lib/libvulkan.so.1"

    if [[ -f "$appdir/resources/shell/mark.svg" ]]; then
      cp "$appdir/resources/shell/mark.svg" "$out/share/icons/hicolor/scalable/apps/executor-browse.svg"
    fi

    for elf in "$appdir/chrome" "$appdir/chrome-sandbox" "$appdir/chrome_crashpad_handler" "$appdir/sq"; do
      if [[ -f "$elf" ]]; then
        patchelf --set-rpath "$appdir:$rpath" "$elf"
        patchelf --set-interpreter "$(cat $NIX_CC/nix-support/dynamic-linker)" "$elf"
      fi
    done

    launcher="$appdir/squishy"
    if [[ ! -x "$launcher" && -x "$appdir/executor-browse" ]]; then
      launcher="$appdir/executor-browse"
    fi

    makeWrapper "$launcher" "$out/bin/squishy" \
      --prefix LD_LIBRARY_PATH : "$appdir:$rpath" \
      --prefix PATH : "$binpath" \
      --suffix PATH : "${lib.makeBinPath [ xdg-utils ]}" \
      --prefix XDG_DATA_DIRS : "$XDG_ICON_DIRS:$GSETTINGS_SCHEMAS_PATH:${addDriverRunpath.driverLink}/share" \
      --add-flags "\''${NIXOS_OZONE_WL:+\''${WAYLAND_DISPLAY:+--ozone-platform-hint=auto --enable-features=WaylandWindowDecorations --enable-wayland-ime=true}}" \
      --add-flags ${lib.escapeShellArg commandLineArgs}

    ln -s "$out/bin/squishy" "$out/bin/executor-browse"
    ln -s "$appdir/sq" "$out/bin/sq"

    runHook postInstall
  '';

  meta = {
    description = "Chromium-based browser with encrypted P2P sync and built-in agent access";
    homepage = "https://executor.sh/browse";
    license = lib.licenses.mit;
    sourceProvenance = with lib.sourceTypes; [ binaryNativeCode ];
    platforms = [ "x86_64-linux" ];
    mainProgram = "executor-browse";
  };
}
