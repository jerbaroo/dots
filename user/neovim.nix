{
  config,
  lib,
  pkgs,
  ...
}:
{
  programs.neovim = {
    defaultEditor = false;
    enable = true;
    initLua = ''
      vim.o.background = '${if config.desktop.theme.name == "catpuccin-latte" then "light" else "dark"}'
      vim.o.termguicolors = true
      local palette = {
        ${lib.concatStringsSep "\n        " (
          lib.mapAttrsToList (
            name: colour: "${name} = ${builtins.toJSON colour.hex},"
          ) config.desktop.theme.palette
        )}
      }
      local highlight = vim.api.nvim_set_hl
      highlight(0, 'Normal', { fg = palette.text })
      highlight(0, 'NormalFloat', { fg = palette.text, bg = palette.mantle })
      highlight(0, 'FloatBorder', { fg = palette.surface2 })
      highlight(0, 'Cursor', { fg = palette.base, bg = palette.rosewater })
      highlight(0, 'CursorLine', { bg = palette.surface0 })
      highlight(0, 'LineNr', { fg = palette.subtext0 })
      highlight(0, 'CursorLineNr', { fg = palette.peach, bold = true })
      highlight(0, 'ColorColumn', { bg = palette.surface0 })
      highlight(0, 'Visual', { bg = palette.surface1 })
      highlight(0, 'Search', { fg = palette.base, bg = palette.yellow })
      highlight(0, 'IncSearch', { fg = palette.base, bg = palette.yellow })
      highlight(0, 'StatusLine', { fg = palette.text, bg = palette.surface0 })
      highlight(0, 'StatusLineNC', { fg = palette.overlay1, bg = palette.mantle })
      highlight(0, 'VertSplit', { fg = palette.surface0 })
      highlight(0, 'Comment', { fg = palette.overlay0, italic = true })
      highlight(0, 'Constant', { fg = palette.lavender })
      highlight(0, 'String', { fg = palette.rosewater })
      highlight(0, 'Identifier', { fg = palette.text })
      highlight(0, 'Function', { fg = palette.flamingo })
      highlight(0, 'Statement', { fg = palette.peach, bold = true })
      highlight(0, 'PreProc', { fg = palette.red })
      highlight(0, 'Type', { fg = palette.blue })
      highlight(0, 'Special', { fg = palette.sky })
      highlight(0, 'Underlined', { fg = palette.blue, underline = true })
      highlight(0, 'Error', { fg = palette.red })
      highlight(0, 'Todo', { fg = palette.yellow })
      highlight(0, 'DiffAdd', { fg = palette.green, bg = palette.mantle })
      highlight(0, 'DiffDelete', { fg = palette.red, bg = palette.mantle })
      highlight(0, 'DiffChange', { fg = palette.yellow, bg = palette.mantle })
      vim.g.colors_name = 'desktop'

      vim.g.mapleader = ' '

      -- Let the terminal control the editor background, even after a theme change.
      local function clear_editor_background()
        vim.cmd('highlight Normal guibg=NONE ctermbg=NONE')
      end

      vim.api.nvim_create_autocmd('ColorScheme', { callback = clear_editor_background })
      clear_editor_background()

      vim.keymap.set('n', '<leader>bp', ':bprevious<CR>')
      vim.keymap.set('n', '<leader>bn', ':bnext<CR>')
      -- bb pick from open buffers
      -- bk kill buffers
      -- bN new empty buffers
      -- fc copy file to
      -- fm move file to
      -- fs save file
      -- SPC .   find file (not fuzzy)
      -- SPC SPC find file in project (fuzzy)
      -- SPC /   search in project (fuzzy)

      -- which-key
      -- snacks: lazygit
      -- lazygit
      -- snacks: smooth scroll
      -- snacks: indent guides
      -- snacks: animate
      -- snacks: dashboard
      -- completion: noice?
      -- lsp
      -- evil-tmux-navigator

      vim.o.colorcolumn = "80"
      vim.o.clipboard="unnamedplus"
      vim.o.tabstop = 2
    '';
    package = pkgs.neovim-unwrapped;
    viAlias = true;
    vimAlias = true;
    vimdiffAlias = true;
  };
}
