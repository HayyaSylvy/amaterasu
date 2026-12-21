{ pkgs, lib, rustPlatform, fetchFromGitHub, buildFHSEnv, makeDesktopItem, symlinkJoin
, pkg-config, patchelf, fontconfig, freetype, gst_all_1, json-glib, glib, libnice
, libxkbcommon, wayland, libGL, libx11, libxcursor, libxi, libxrandr, libxcb
, firefox
, browser ? firefox   # used for Microsoft sign-in
}:

let
  version = "0.6.4-unstable-2026-12-20";

  # dlopen'ed at run time by Slint/winit and the launcher itself
  dlopened = [
    fontconfig freetype libxkbcommon wayland libGL
    libx11 libxcursor libxi libxrandr libxcb
  ];

  unwrapped = rustPlatform.buildRustPackage {
    pname = "nexus-launcher-unwrapped";
    inherit version;

    src = fetchFromGitHub {
      owner = "domsvoboda";
      repo = "nexus-launcher";
      rev = "6985133ce4a396b3848f108ee1bf1724924876dc";
      hash = "sha256-s8UMfBZaFxQ6X21j5O2nuVj3Tih3RM9qTY2Yb0H+ZEU=";
    };

    cargoLock.lockFile = ./Cargo.lock;

    # "appimage" is upstream's end-user mode: profiles in XDG_DATA_HOME and a
    # downloaded backend. Without it, data goes into the build directory.
    buildFeatures = [ "appimage" ];

    nativeBuildInputs = [ pkg-config patchelf ];
    buildInputs = [
      fontconfig glib json-glib libnice
      gst_all_1.gstreamer gst_all_1.gst-plugins-base gst_all_1.gst-plugins-bad
    ];

    postPatch = ''
      # Inside the FHS user namespace, root-owned files show up as uid 65534.
      for f in src/core.rs src/app_paths.rs src/steam_install.rs \
               src/core_login_browser.rs src/core_browser_flatpak.rs \
               src/native_overlay_achievement_audio.rs \
               src/platform/browser_chooser.rs; do
        grep -Eq 'uid\(\) *[!=]= *0' "$f" || { echo "patch target gone: $f"; exit 1; }
        sed -Ei \
          -e 's/\b([a-z_]+)\.uid\(\) *== *0\b/[0, 65534].contains(\&\1.uid())/g' \
          -e 's/\b([a-z_]+)\.uid\(\) *!= *0\b/![0, 65534].contains(\&\1.uid())/g' \
          "$f"
      done

      # The voice helper clears its environment; tell it where plugins are.
      substituteInPlace src/core_party_media.rs --replace-fail \
        '.env("HOME", scratch)' \
        '.env("GST_PLUGIN_SYSTEM_PATH_1_0", "/usr/lib/gstreamer-1.0").env("HOME", scratch)'
    '';

    env.NEXUS_BUILD_PARTY_MEDIA = "1";
    doCheck = false; # tests expect /usr/bin tools and a desktop session

    # The launcher insists on a .../usr/bin/nexus layout.
    postInstall = ''
      mkdir -p $out/usr
      mv $out/bin $out/usr/bin
      install -Dm644 assets/icon.png \
        $out/share/icons/hicolor/512x512/apps/org.xodusgaming.nexus.png
    '';

    postFixup = ''
      patchelf --add-rpath ${lib.makeLibraryPath dlopened} $out/usr/bin/nexus
    '';
  };

  fhs = buildFHSEnv {
    name = "nexus-launcher";
    runScript = "${unwrapped}/usr/bin/nexus";
    multiArch = true; # 32-bit libraries for Wine

    targetPkgs = p: dlopened ++ [ browser ] ++ (with p; [
      python3 gtk3 glib dbus openssl zlib curl nss nspr
      vulkan-loader alsa-lib libpulseaudio pulseaudio pipewire udev
      libnice libxext libxfixes libxcomposite libxrender libxtst
      gnutls
    ]) ++ (with p.gst_all_1; [
      gstreamer gst-plugins-base gst-plugins-good gst-plugins-bad
    ]);

    multiPkgs = p: with p; [
      libGL vulkan-loader alsa-lib libpulseaudio freetype fontconfig
      libx11 libxext zlib gnutls
    ];
  };

  desktop = makeDesktopItem {
    name = "org.xodusgaming.nexus";
    desktopName = "Nexus Launcher";
    exec = "nexus-launcher";
    icon = "org.xodusgaming.nexus";
    categories = [ "Game" ];
    startupWMClass = "org.xodusgaming.nexus";
  };
in
symlinkJoin {
  name = "nexus-launcher-${version}";
  paths = [ fhs desktop ];
  postBuild = ''
    mkdir -p $out/share
    cp -r ${unwrapped}/share/icons $out/share/
  '';
  meta = {
    description = "Launcher for Microsoft Store PC games on Linux";
    homepage = "https://github.com/domsvoboda/nexus-launcher";
    license = lib.licenses.mit; # the downloaded backend/runtimes are separate
    platforms = [ "x86_64-linux" ];
    mainProgram = "nexus-launcher";
  };
}
