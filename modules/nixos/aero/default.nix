{
  pkgs,
  lib,
  ccacheStdenv,
  ...
}:
let
  libplasma = pkgs.homa.callPackage ./kde/libplasma.nix { };
  plasmashell = pkgs.homa.callPackage ./kde/plasmashell.nix {
    inherit libplasma;
  };
  common-cmake-flags = ([
    "-DCMAKE_BUILD_TYPE=Release"
    "-DBUILD_KF6=ON"
    "-DPlasma_DIR=${libplasma.dev}/lib/cmake/Plasma"
    "-DPlasmaQuick_DIR=${libplasma.dev}/lib/cmake/PlasmaQuick"
    "-DKPLUGINFACTORY_INCLUDE=${pkgs.kdePackages.kcoreaddons.dev}/include/KF6/KCoreAddons"
  ]);
  # Source: https://github.com/Rotlug/aerothemeplasma-nixos/blob/8452aa903e76f9c20a62024c6d6f2c4be6933c8d/default.nix#L23-L70
  mkAeroDerivation = lib.extendMkDerivation {
    constructDrv = ccacheStdenv.mkDerivation;

    extendDrvArgs =
      final:
      args@{
        pname,
        version ? "0.0.1",
        src,
        cmakeFlags ? [ ],
        nativeBuildInputs ? [ ],
        buildInputs ? [ ],
        ...
      }:
      let
        defaultNative = with pkgs; [
          cmake
          ninja
          pkg-config
          libplasma.dev
          kdePackages.extra-cmake-modules
          kdePackages.wrapQtAppsHook
          kdePackages.kcoreaddons.dev
        ];
        defaultBuild = with pkgs.kdePackages; [
          kwin
          krunner
          ksvg
          knotifyconfig
          kstatusnotifieritem
          kitemmodels
          plasma-workspace
          plasma-activities
          plasma-activities-stats
          plasma5support
          qtbase
          qttools
          qtwayland
        ];
      in
      args
      // {
        inherit pname version src;
        cmakeFlags = common-cmake-flags ++ cmakeFlags;
        nativeBuildInputs = defaultNative ++ nativeBuildInputs;
        buildInputs = defaultBuild ++ buildInputs;
      };
  };
  aero = pkgs.homa.callPackage ./plasma/aerothemeplasma.nix {
    inherit mkAeroDerivation plasmashell;
  };
  smod = pkgs.homa.callPackage ./kde/smod.nix {
    inherit mkAeroDerivation aero;
  };
in
{
  inherit smod libplasma plasmashell;
  aerothemeplasma = aero;
  components = pkgs.homa.callPackage ./kde/aero.nix {
    inherit mkAeroDerivation;
  };
  desktopcontainment = pkgs.homa.callPackage ./plasma/desktopcontainment.nix {
    inherit mkAeroDerivation aero;
  };
  fonts = pkgs.homa.callPackage ./misc/fonts.nix { };
  icons = pkgs.homa.callPackage ./misc/icons.nix {
    inherit mkAeroDerivation;
  };
  kcmloader = pkgs.homa.callPackage ./misc/kcmloader.nix {
    inherit mkAeroDerivation aero;
  };
  kwin = pkgs.homa.callPackage ./kde/kwin.nix {
    inherit mkAeroDerivation;
  };
  libshowdesktop = pkgs.homa.callPackage ./kde/libshowdesktop.nix {
    inherit mkAeroDerivation;
  };
  libtaskmanager = pkgs.homa.callPackage ./kde/libtaskmanager.nix {
    inherit mkAeroDerivation;
  };
  notifications = pkgs.homa.callPackage ./plasma/notifications.nix {
    inherit mkAeroDerivation aero;
  };
  plasma-video-wallpaper = pkgs.homa.callPackage ./plasma/plasma-video-wallpaper.nix {
    inherit mkAeroDerivation;
  };
  sevenstart = pkgs.homa.callPackage ./plasma/sevenstart.nix {
    inherit mkAeroDerivation aero;
  };
  seventasks = pkgs.homa.callPackage ./plasma/seventasks.nix {
    inherit mkAeroDerivation aero;
  };
  smodglow = pkgs.homa.callPackage ./kde/smodglow.nix {
    inherit mkAeroDerivation smod;
  };
  sounds = pkgs.homa.callPackage ./misc/sounds.nix {
    inherit mkAeroDerivation;
  };
  systemtray = pkgs.homa.callPackage ./plasma/systemtray.nix {
    inherit mkAeroDerivation aero;
  };
  uac-polkit-agent = pkgs.homa.callPackage ./kde/uac-polkit-agent.nix {
    inherit mkAeroDerivation;
  };
}
