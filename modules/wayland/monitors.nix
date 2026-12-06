_: {
  flake.modules.homeManager.wayland =
    {
      config,
      lib,
      ...
    }:
    let
      inherit (lib) mkOption types;

      monitor = types.submodule {
        options = {
          name = mkOption {
            type = types.str;
            description = "Connector name, as in `HDMI-A-1`.";
          };

          width = mkOption { type = types.ints.positive; };
          height = mkOption { type = types.ints.positive; };

          refresh = mkOption {
            type = types.numbers.positive;
            default = 60;
          };

          x = mkOption {
            type = types.int;
            default = 0;
          };

          y = mkOption {
            type = types.int;
            default = 0;
          };

          scale = mkOption {
            type = types.numbers.positive;
            default = 1;
          };
        };
      };

      toKanshiOutput = m: {
        criteria = m.name;
        status = "enable";
        mode = "${toString m.width}x${toString m.height}@${toString m.refresh}Hz";
        position = "${toString m.x},${toString m.y}";
        # kanshi wants a float, the option defaults to int 1
        scale = m.scale * 1.0;
      };

      names = map (m: m.name) config.desktop.monitors;
    in
    {
      options.desktop.monitors = mkOption {
        type = types.listOf monitor;
        default = [ ];
        description = "Outputs applied by kanshi whenever they connect.";
      };

      config = {
        assertions = [
          {
            assertion = lib.allUnique names;
            message = "desktop.monitors: duplicate connector in ${lib.concatStringsSep ", " names}";
          }
        ];

        services.kanshi = {
          enable = config.desktop.monitors != [ ];
          systemdTarget = "graphical-session.target";
          settings = [
            {
              profile = {
                name = "default";
                outputs = map toKanshiOutput config.desktop.monitors;
              };
            }
          ];
        };
      };
    };
}
