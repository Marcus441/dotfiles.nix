_: {
  flake.modules.homeManager.core =
    { config, ... }:
    let
      c = config.terminal.colors;
    in
    {
      programs.fzf = {
        enable = true;
        defaultCommand = "fd --type f --hidden --follow --exclude .git";
        colors = {

          fg = c.foreground;
          "fg+" = c.brightWhite;
          bg = c.background;
          "bg+" = c.selectionBackground;
          hl = c.blue;
          "hl+" = c.brightBlue;
          gutter = c.background;

          info = c.cyan;
          prompt = c.green;
          pointer = c.magenta;
          marker = c.brightYellow;
          spinner = c.yellow;
          header = c.white;
          query = c.foreground;
          disabled = c.brightBlack;
          border = c.brightBlack;
          separator = c.brightBlack;
          scrollbar = c.brightBlack;
          label = c.blue;

          preview-fg = c.foreground;
          preview-bg = c.background;
          preview-border = c.brightBlack;
          preview-scrollbar = c.brightBlack;
          preview-label = c.brightBlue;

          list-fg = c.foreground;
          list-bg = c.background;
          list-border = c.brightBlack;
          list-label = c.blue;
        };
      };
    };
}
