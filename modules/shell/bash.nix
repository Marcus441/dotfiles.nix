_: {
  flake.modules.homeManager.core =
    { lib, config, ... }:
    {
      home.shellAliases = {
        ls = "ls --color=auto -p";
        ll = "ls -alh";
        grep = "grep --color=auto";
      };

      programs.bash = {
        enable = true;

        historyControl = [
          "ignoredups"
          "ignorespace"
        ];
        historyFileSize = 5000;
        historySize = 5000;

        initExtra = ''
          shopt -s globstar extglob nullglob dirspell cdspell

        ''
        + lib.optionalString config.programs.foot.enable ''
          osc7_cwd() {
              local strlen=''${#PWD}
              local encoded=""
              local pos c o
              for (( pos=0; pos<strlen; pos++ )); do
                  c=''${PWD:$pos:1}
                  case "$c" in
                      [-/:_.!\'\(\)~[:alnum:]] ) o="''${c}" ;;
                      * ) printf -v o '%%%02X' "'''''${c}" ;;
                  esac
                  encoded+="''${o}"
              done
              printf '\e]7;file://%s%s\e\\' "''${HOSTNAME}" "''${encoded}"
          }
          PROMPT_COMMAND=''${PROMPT_COMMAND:+''${PROMPT_COMMAND%;}; }osc7_cwd
        '';
      };

      programs.readline = {
        enable = true;
        variables = {
          completion-ignore-case = true;
          completion-map-case = true;
          show-all-if-ambiguous = true;
          mark-directories = true;
          mark-symlinked-directories = true;
          skip-completed-text = true;
          colored-stats = true;
        };
      };
    };
}
