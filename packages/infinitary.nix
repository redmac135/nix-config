# Adapted from Infinitary's v0.8.19 packaging/linux/nix/package.nix.in (MIT).
# Release checksums: infinitary-labs/homebrew-tap, infinitary-builds.json,
# commit c924f24ae6273e51f86180efe450318d06ca51e4.
{
  lib,
  stdenv,
  fetchurl,
  autoPatchelfHook,
  makeWrapper,
  alsa-lib,
  at-spi2-atk,
  at-spi2-core,
  cairo,
  cups,
  dbus,
  expat,
  git,
  glib,
  gtk3,
  libdrm,
  libgbm,
  libGL,
  libnotify,
  libsecret,
  libuuid,
  libxkbcommon,
  nspr,
  nss,
  pango,
  systemd,
  vulkan-loader,
  wayland,
  xdg-utils,
  xvfb,
  libx11,
  libxcomposite,
  libxdamage,
  libxext,
  libxfixes,
  libxrandr,
  libxscrnsaver,
  libxtst,
  libxcb,
  libxshmfence,
}: let
  version = "0.8.19";
  sources = {
    x86_64-linux = {
      arch = "amd64";
      sha256 = "8884ba00f44db432d361c50e57fd92599630845707bdc5ce315e4d95cfa5e159";
      muslLibc = "libc.musl-x86_64.so.1";
    };
    aarch64-linux = {
      arch = "arm64";
      sha256 = "df31e93c6e07b335c844d37a1336c1aa3f064044cd2a787f4ee1c1990c58b491";
      muslLibc = "libc.musl-aarch64.so.1";
    };
  };
  source = sources.${stdenv.hostPlatform.system};
in
stdenv.mkDerivation {
  pname = "infinitary";
  inherit version;
  # Keep src out of the function arguments: callPackage otherwise injects pkgs.src.
  src = fetchurl {
    url = "https://github.com/infinitary-labs/homebrew-tap/releases/download/infinitary-v${version}/infinitary-${version}-linux-${source.arch}.deb";
    inherit (source) sha256;
  };

  nativeBuildInputs = [
    autoPatchelfHook
    makeWrapper
  ];

  buildInputs = [
    alsa-lib
    at-spi2-atk
    at-spi2-core
    cairo
    cups
    dbus
    expat
    glib
    gtk3
    libdrm
    libgbm
    libnotify
    libsecret
    libuuid
    libxkbcommon
    nspr
    nss
    pango
    stdenv.cc.cc.lib
    libx11
    libxcomposite
    libxdamage
    libxext
    libxfixes
    libxrandr
    libxscrnsaver
    libxtst
    libxcb
    libxshmfence
  ];

  # The package carries glibc code for its chip only; never satisfy a musl library.
  autoPatchelfIgnoreMissingDeps = [source.muslLibc];

  # Loaded by name while the app runs, so autoPatchelf cannot see them.
  runtimeDependencies = [
    (lib.getLib libsecret)
    (lib.getLib systemd)
    libGL
    vulkan-loader
    wayland
  ];

  unpackPhase = ''
    runHook preUnpack
    ar x "$src"
    tar xf data.tar.*
    runHook postUnpack
  '';

  installPhase = ''
    runHook preInstall
    mkdir -p "$out/lib" "$out/bin"
    cp -r opt/infinitary "$out/lib/infinitary"
    cp -r usr/share "$out/share"
    # Chromium's sandbox runs through the system's user namespaces on NixOS;
    # the store holds no setuid helper and no AppArmor profile.
    rm -f "$out/lib/infinitary/resources/apparmor-profile"
    # git: Linux ships no git of its own; the app's crew works through this one.
    # Xvfb: running work for another computer, the app draws its hidden
    # windows on a display of its own.
    makeWrapper "$out/lib/infinitary/infinitary" "$out/bin/infinitary" \
      --prefix PATH : ${
        lib.makeBinPath [
          git
          xdg-utils
          xvfb
        ]
      } \
      --prefix LD_LIBRARY_PATH : ${
        lib.makeLibraryPath [
          # koffi's native module dlopens libsecret; the executable's runpath
          # alone does not reach that module's lookup.
          libsecret
          glib
          libGL
          vulkan-loader
        ]
      }
    # Firstmate 3000's command, which this package takes the place of
    # (docs/linux-packages.md, "Arch, Omarchy and NixOS").
    ln -s "$out/bin/infinitary" "$out/bin/firstmate-3000"
    # Your own command by its short name, and its old name for one release
    # (docs/linux-packages.md, "Your own command").
    ln -s "$out/lib/infinitary/resources/axi-bin/infinitary-axi" "$out/bin/infinitary-axi"
    ln -s "$out/lib/infinitary/resources/axi-bin/infinitary-inbox-axi" "$out/bin/infinitary-inbox-axi"
    substituteInPlace "$out/share/applications/infinitary.desktop" \
      --replace-fail "/opt/infinitary/infinitary" "$out/bin/infinitary"
    # What the app's update notice reads (src/core/update/linuxInstall.ts): a
    # Nix package of its own channel, updated with nix-env.
    printf 'nix\n' > "$out/lib/infinitary/resources/package-type"
    printf '%s\n' '{"schemaVersion":1,"channel":"stable","version":"${version}"}' > "$out/lib/infinitary/resources/update-channel.json"
    runHook postInstall
  '';

  meta = {
    description = "Your own AI studio: a first mate and crew that work for you";
    homepage = "https://getinfinitary.com/";
    license = lib.licenses.mit;
    mainProgram = "infinitary";
    platforms = builtins.attrNames sources;
    sourceProvenance = [lib.sourceTypes.binaryNativeCode];
  };
}
