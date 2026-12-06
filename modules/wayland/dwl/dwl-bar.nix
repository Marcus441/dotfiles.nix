_: {
  flake.modules.homeManager.dwl-bar =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      inherit (config.desktop) font;

      somebar = pkgs.somebar.override {
        conf = pkgs.writeText "somebar-config.hpp" ''
          #pragma once
          #include "common.hpp"

          constexpr bool topbar = false;

          constexpr int paddingX = 10;
          constexpr int paddingY = 3;

          constexpr const char* font = "${font.name} 12";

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
      };
    in
    {
      dwl.bar = somebar;
    };
}
