{ pkgs, libplasma }:
pkgs.kdePackages.plasma-workspace.overrideAttrs (oldAttrs: {
  pname = "aero-plasmashell";
  postPatch = ''
    shopt -s globstar
    substituteInPlace libkworkspace/CMakeLists.txt \
      --replace-quiet 'URI "org.kde.kworkspace' 'URI "io.gitgud.wackyideas.workspace'
    substituteInPlace components/**/*.qml applets/**/*.qml \
      --replace-quiet "import org.kde.kworkspace." "import io.gitgud.wackyideas.kworkspace."
  '';
  cmakeFlags = oldAttrs.cmakeFlags ++ [
    "-DPlasma_DIR=${libplasma.dev}/lib/cmake/Plasma"
    "-DPlasmaQuick_DIR=${libplasma.dev}/lib/cmake/PlasmaQuick"
  ];
  buildInputs = (oldAttrs.buildInputs or [ ]) ++ [ libplasma ];
  excludeDependencies = [ "libplasma" ];
  outputs = [ "out" ];
  ninjaFlags = [
    "plasmashell"
    "startplasma-wayland"
    "klookandfeel"
    "kworkspace"
    "ksplashqml"
  ];
  installPhase = ''
    runHook preInstall
    ninja shell/install startkde/install libklookandfeel/install libkworkspace/install ksplash/install
    runHook postInstall
  '';
  passthru.providedSessions = [ ];
})
