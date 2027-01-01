{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.services.basalt;
in
{
  options.services.basalt = {
    enable = lib.mkEnableOption "Basalt HTTP server";
    package = lib.mkPackageOption pkgs "basalt-llm" { };
    settings = lib.mkOption {
      type = lib.types.attrs;
      default = { };
      example = {
        version = 2;
        server = {
          host = "127.0.0.1";
          port = 8080;
        };
        models = [ ];
      };
      description = "Basalt configuration, written as JSON and passed to `basalt serve --config`.";
    };
  };

  config = lib.mkIf cfg.enable {
    systemd.services.basalt = {
      description = "Basalt HTTP server";
      wants = [ "network.target" ];
      after = [ "network.target" ];
      wantedBy = [ "multi-user.target" ];
      # TODO: remove once migrated to `fetchHuggingFaceModel` derivation.
      unitConfig.StartLimitIntervalSec = 0;
      serviceConfig = {
        ExecStart = "${lib.getExe cfg.package} serve --lazy --config ${
          (pkgs.formats.json { }).generate "basalt-config.json" cfg.settings
        }";
        ExecReload = "${lib.getExe' pkgs.coreutils "kill"} -HUP $MAINPID";
        Restart = "on-failure";
        RestartSec = 180;

        # DynamicUser = true;
        User = "ducanh";
        Group = "users";
        StateDirectory = "basalt";
        CacheDirectory = "basalt";
        WorkingDirectory = "/var/lib/basalt";
        Environment = [ "HOME=/var/lib/basalt" ];

        AmbientCapabilities = [ "" ];
        CapabilityBoundingSet = [ "" ];
        LockPersonality = true;
        MemoryDenyWriteExecute = true;
        NoNewPrivileges = true;
        PrivateDevices = false; # Required for GPU support.
        PrivateMounts = true;
        PrivateTmp = true;
        PrivateUsers = true;
        ProcSubset = "all"; # Basalt reads /proc/meminfo and /proc/pressure/memory.
        ProtectClock = true;
        ProtectControlGroups = true;
        ProtectHome = true;
        ProtectHostname = true;
        ProtectKernelLogs = true;
        ProtectKernelModules = true;
        ProtectKernelTunables = true;
        ProtectProc = "invisible";
        ProtectSystem = "strict";
        RemoveIPC = true;
        RestrictAddressFamilies = [
          "AF_INET"
          "AF_INET6"
          "AF_UNIX"
        ];
        RestrictNamespaces = true;
        RestrictRealtime = true;
        RestrictSUIDSGID = true;
        SystemCallArchitectures = "native";
        SystemCallErrorNumber = "EPERM";
        SystemCallFilter = [
          "@system-service"
          "~@privileged"
        ];
      };
    };
  };
}
