# The vatlas binary, built from Cargo.lock alone: no generated Cargo.nix, so a
# dependency bump (equilibrium's, or anyone's) needs no regeneration step.
#
# Atlas opens a window through winit (Wayland, with X11 as the fallback) and
# draws with wgpu (Vulkan, or GL), all loaded at run time with dlopen: the
# wrapper puts those libraries on LD_LIBRARY_PATH. The GPU driver itself comes
# from the host (/run/opengl-driver on NixOS).
{
  lib,
  rustPlatform,
  makeWrapper,
  python3,
  aws-lc,
  pkg-config,
  cacert,
  wayland,
  libxkbcommon,
  vulkan-loader,
  libGL,
  openssh,
  xorg,
}: let
  manifest = (lib.importTOML ../Cargo.toml).package;
  runtimeLibs = [
    wayland
    libxkbcommon
    vulkan-loader
    libGL
    xorg.libX11
    xorg.libXcursor
    xorg.libXi
    xorg.libXrandr
  ];
in
  rustPlatform.buildRustPackage {
    pname = manifest.name;
    inherit (manifest) version;
    src = lib.fileset.toSource {
      root = ../.;
      # The target pictures: the pixel tests compare the screenshot with them.
      fileset = lib.fileset.unions [../Cargo.toml ../Cargo.lock ../build.rs ../src ../spec ../changes ../tests ../assets ../docs/mockups/target/Target.png ../docs/mockups/target/Target-Lenses.png ../docs/mockups/target/Target-History.png];
    };
    cargoLock = {
      lockFile = ../Cargo.lock;
      # id_effect_graph and its siblings are git dependencies (until id_effect
      # 0.14 is on crates.io), pinned by revision in Cargo.lock: fetched with
      # builtins.fetchGit, so a bump needs no hash.
      allowBuiltinFetchGit = true;
    };
    # python3: stylo (Blitz's CSS engine) generates code with it at build time.
    # aws-lc + pkg-config: rustls's crypto (through id_effect_platform's
    # reqwest). nixpkgs' cargo hook sets AWS_LC_SYS_USE_SYSTEM=1, so aws-lc-sys
    # finds and links this one (as nixpkgs' own crate override does).
    nativeBuildInputs = [makeWrapper python3 pkg-config];
    buildInputs = [aws-lc];
    # The tests are the Voltaic `test` blocks: the pure core, the scripted
    # source and vpilot, and a headless screenshot (vello_cpu, no GPU, no
    # window, the embedded font).
    doCheck = true;
    # The long texts' HTTP client (id_effect_platform's reqwest on rustls) loads
    # the system's root certificates when it is made, even for vpilot's plain
    # http on loopback. The sandbox has none (stdenv points SSL_CERT_FILE at a
    # file that is not there), so the tests get nixpkgs' bundle.
    preCheck = ''
      export SSL_CERT_FILE=${cacert}/etc/ssl/certs/ca-bundle.crt
    '';
    # ssh-keygen: acts on other hosts are signed with it (id_vpilot's client);
    # on PATH after the user's own, so an agent-backed key keeps working.
    postFixup = ''
      wrapProgram $out/bin/vatlas \
        --prefix LD_LIBRARY_PATH : ${lib.makeLibraryPath runtimeLibs} \
        --suffix PATH : ${lib.makeBinPath [openssh]}
    '';
    meta = {
      inherit (manifest) description;
      homepage = manifest.repository;
      license = lib.licenses.mit;
      platforms = lib.platforms.linux;
      mainProgram = "vatlas";
    };
  }
