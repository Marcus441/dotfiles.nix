_: {
  flake.modules.homeManager.dwl-bar =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      inherit (lib) mkOption types;
      inherit (config.desktop) font;
      cfg = config.dwl.status;

      somebar =
        (pkgs.somebar.override {
          conf = pkgs.writeText "somebar-config.hpp" ''
            #pragma once
            #include "common.hpp"

            constexpr bool topbar = false;

            constexpr int paddingX = ${toString config.dwl.barPadding.x};
            constexpr int paddingY = ${toString config.dwl.barPadding.y};

            constexpr const char* font = "${font.name} ${toString font.bar.size}";

            constexpr ColorScheme colorInactive = {Color(0xbb, 0xbb, 0xbb), Color(0x22, 0x22, 0x22)};
            constexpr ColorScheme colorActive = {Color(0xee, 0xee, 0xee), Color(0x00, 0x55, 0x77)};
            constexpr const char* termcmd[] = {"${lib.getExe pkgs.foot}", nullptr};

            static std::vector<std::string> tagNames = {
              "1", "2", "3",
              "4", "5", "6",
              "7", "8", "9",
            };

            constexpr Button buttons[] = {
              { ClkStatusText, BTN_RIGHT, spawn, {.v = termcmd} },
            };
          '';
        }).overrideAttrs
          (old: {
            patches = (old.patches or [ ]) ++ [
              ../../../patches/somebar-hidpi.patch
              ../../../patches/somebar-layer-surface-closed.patch
            ];
          });

      component = fn: fmt: arg: { inherit fn fmt arg; };

      blocks = lib.filter (b: b != [ ]) [
        (lib.optional (cfg.temperature != null) (component "temp" "Temp: %s °C" cfg.temperature))
        [ (component "disk_free" "%s" "/") ]
        (lib.optionals (cfg.wifi != null) [
          (component "wifi_perc" "W: (%s%%)" cfg.wifi)
          (component "ipv4" " Leaked IP: %s" cfg.wifi)
        ])
        (lib.optional (cfg.ethernet != null) (component "ipv4" "E: %s" cfg.ethernet))
        (lib.optionals (cfg.battery != null) [
          (component "battery_state" "%s" cfg.battery)
          (component "battery_perc" " %s%%" cfg.battery)
          (component "battery_remaining" " %s" cfg.battery)
        ])
        [ (component "load_avg" "Loads: %s" null) ]
        [ (component "datetime" "%s" "%F %T") ]
      ];

      cString = s: if s == null then "NULL" else builtins.toJSON s;

      toArg = sep: c: "  { ${c.fn}, ${cString (sep + c.fmt)}, ${cString c.arg} },";

      args = lib.concatLists (
        lib.imap0 (i: lib.imap0 (j: toArg (if i > 0 && j == 0 then " | " else ""))) blocks
      );

      slstatus = pkgs.slstatus.override {
        patches = [ ../../../patches/slstatus-nl80211-nested-attrs.patch ];
        conf = ''
          const unsigned int interval = 5000;

          static const char unknown_str[] = "n/a";

          #define MAXLEN 2048

          static const struct arg args[] = {
          ${lib.concatStringsSep "\n" args}
          };
        '';
      };

      nullableStr =
        description:
        mkOption {
          type = types.nullOr types.str;
          default = null;
          inherit description;
        };
    in
    {
      options.dwl.status = {
        temperature = nullableStr "Sensor file (millidegrees) shown as the CPU temperature.";
        wifi = nullableStr "Wireless interface shown in the status.";
        ethernet = nullableStr "Wired interface shown in the status.";
        battery = nullableStr "Battery name under /sys/class/power_supply.";
      };

      options.dwl.barPadding = {
        x = mkOption {
          type = types.ints.unsigned;
          default = 5;
          description = "Horizontal padding around each bar item, in logical pixels.";
        };
        y = mkOption {
          type = types.ints.unsigned;
          default = 1;
          description = "Padding above and below the bar text, in logical pixels.";
        };
      };

      config = {
        dwl.bar = somebar;

        home.packages = [
          (pkgs.writeShellApplication {
            name = "somebar-status";
            runtimeInputs = [
              slstatus
              somebar
            ];
            text = ''
              slstatus -s | while IFS= read -r line; do
                somebar -c status "$line" || true
              done
            '';
          })
        ];

        desktop.autostart = [ "somebar-status" ];
      };
    };
}
