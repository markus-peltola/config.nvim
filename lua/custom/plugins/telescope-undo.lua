-- ============================================================
-- Telescope undo tree browser
-- ============================================================
-- Persistent undo history is enabled via `vim.o.undofile = true` in init.lua,
-- so undo state survives across sessions (stored in stdpath('state')/undo).
-- This plugin adds a Telescope picker to browse and restore any past state.
--
-- The extension's options live in the main `telescope.setup{}` call in
-- init.lua (Section 4), alongside `ui-select` — that is where Telescope reads
-- per-extension config from. Here we only install the plugin and load the
-- extension (which must happen after `vim.pack.add` puts it on runtimepath).

local function gh(repo) return 'https://github.com/' .. repo end

vim.pack.add {
  gh 'debugloop/telescope-undo.nvim',
  -- telescope.nvim and plenary.nvim are already installed in init.lua Section 4,
  -- listed here only to make this file's dependencies explicit.
  gh 'nvim-telescope/telescope.nvim',
  gh 'nvim-lua/plenary.nvim',
}

require('telescope').load_extension 'undo'

vim.keymap.set('n', '<leader>u', '<cmd>Telescope undo<CR>', { desc = 'Undo tree ([U]ndo history)' })
