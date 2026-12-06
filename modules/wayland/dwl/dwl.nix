_: {
  flake.modules.homeManager.dwl =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      cfg = config.dwl;

      systemctl = lib.getExe' pkgs.systemd "systemctl";
      dbusUpdateEnv = lib.getExe' pkgs.dbus "dbus-update-activation-environment";
      sleep = lib.getExe' pkgs.coreutils "sleep";

      dwl =
        (pkgs.dwl.override {
          configH = import ./_config-h.nix { inherit config lib pkgs; };
        }).overrideAttrs
          (old: {
            patches = (old.patches or [ ]) ++ cfg.patches;
            buildInputs = (old.buildInputs or [ ]) ++ cfg.buildInputs;
          });

      launchBar = lib.optionalString (cfg.bar != null) ''
        # an explicit redirect keeps dwl's status pipe instead of /dev/null
        ${lib.getExe cfg.bar} <&0 &
      '';

      autostart = pkgs.writeShellScript "dwl-autostart" ''
        ${launchBar}exec <&-
        ${dbusUpdateEnv} --systemd \
          WAYLAND_DISPLAY DISPLAY XDG_CURRENT_DESKTOP XDG_SESSION_TYPE
        ${systemctl} --user start dwl-session.target

        ${lib.concatMapStrings (c: "${c} &\n") config.desktop.autostart}
        # dwl SIGTERMs this process group on exit; survive it so the stop below runs
        trap : TERM
        ${sleep} infinity &
        wait
        ${systemctl} --user stop dwl-session.target
      '';
    in
    {
      options.dwl = {
        bar = lib.mkOption {
          type = lib.types.nullOr lib.types.package;
          default = null;
          description = "somebar-style bar launched with dwl's status on stdin.";
        };

        patches = lib.mkOption {
          type = lib.types.listOf lib.types.path;
          default = [ ];
          description = "Patches applied to nixpkgs' dwl.";
        };

        buildInputs = lib.mkOption {
          type = lib.types.listOf lib.types.package;
          default = [ ];
          description = "Extra build inputs the patches need.";
        };
      };

      config = {
        home.packages = [
          dwl
          (pkgs.writeShellScriptBin "dwl-start" ''
            ${lib.getExe' dwl "dwl"} -s ${autostart}
            # fallback stop for when dwl crashes without signalling the -s child
            ${systemctl} --user stop dwl-session.target
          '')
        ];

        systemd.user.targets.dwl-session.Unit = {
          Description = "dwl compositor session";
          BindsTo = [ "graphical-session.target" ];
          Wants = [ "graphical-session-pre.target" ];
          After = [ "graphical-session-pre.target" ];
        };
      };
    };

  flake.modules.nixos.dwl =
    { pkgs, ... }:
    let
      session = pkgs.writeShellScript "dwl-session" ''
        hm_vars="$HOME/.nix-profile/etc/profile.d/hm-session-vars.sh"
        [ -f "$hm_vars" ] && . "$hm_vars"
        export PATH="$HOME/.nix-profile/bin:$PATH"
        export XDG_CURRENT_DESKTOP=dwl
        export XDG_SESSION_TYPE=wayland

        exec dwl-start
      '';

      desktopEntry = pkgs.writeTextFile {
        name = "dwl-session";
        destination = "/share/wayland-sessions/dwl.desktop";
        text = ''
          [Desktop Entry]
          Name=dwl
          Comment=dwl
          Exec=${session}
          Type=Application
        '';
        passthru.providedSessions = [ "dwl" ];
      };
    in
    {
      services.displayManager.sessionPackages = [ desktopEntry ];

      xdg.portal = {
        enable = true;
        wlr.enable = true;
        extraPortals = [ pkgs.xdg-desktop-portal-gtk ];
        config.dwl = {
          default = [ "gtk" ];
          "org.freedesktop.impl.portal.Screenshot" = [ "wlr" ];
          "org.freedesktop.impl.portal.ScreenCast" = [ "wlr" ];
          "org.freedesktop.impl.portal.Secret" = [ "gnome-keyring" ];
        };
      };

      services.gnome.gnome-keyring.enable = true;
    };
}
