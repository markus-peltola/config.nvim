-- You can add your own plugins here or in other files in this directory!
-- See the kickstart.nvim README for more information.
-- This kickstart uses `vim.pack` (Neovim 0.12+), not lazy.nvim.

-- Iterate over all Lua files in the plugins directory and load them.
-- `vim.fs.dir()` iteration order is unspecified and must not be relied upon.
local plugins_dir = vim.fs.joinpath(vim.fn.stdpath 'config', 'lua', 'custom', 'plugins')
for file_name, type in vim.fs.dir(plugins_dir, { follow = true }) do
  if (type == 'file' or type == 'link') and file_name:match '%.lua$' and file_name ~= 'init.lua' then
    local module = file_name:gsub('%.lua$', '')
    require('custom.plugins.' .. module)
  end
end

-- ============================================================
-- Editor options
-- ============================================================
vim.opt.tabstop = 2
vim.opt.softtabstop = 2
vim.opt.shiftwidth = 2
vim.opt.expandtab = true
vim.opt.colorcolumn = '140'

-- Use Tab for buffer navigation (Shift+Tab and Shift+S-Tab for previous/next)
vim.keymap.set("n", "<Tab>", ":bnext<CR>", { silent = true, desc = 'Next buffer' })
vim.keymap.set("n", "<S-Tab>", ":bprevious<CR>", { silent = true, desc = 'Previous buffer' })

-- Avoid auto commenting new lines (add 'c' here as well if it continues unwanted)
vim.api.nvim_create_autocmd('FileType', {
  pattern = '*',
  callback = function() vim.opt.formatoptions:remove { 'r', 'o' } end,
})

-- ============================================================
-- Core keymaps
-- ============================================================
vim.keymap.set('n', 'n', 'nzz', { desc = 'Search next and center screen' })
vim.keymap.set('n', 'N', 'Nzz', { desc = 'Search previous and center screen' })
require('which-key').add { { '<leader>b', group = '[B]uffer' } }
vim.keymap.set('n', '<leader>bd', ':bd<CR>', { silent = true, desc = '[B]uffer [D]elete' })
vim.keymap.set('n', 's', function() require('which-key').show({ keys = 's', mode = 'n', auto = true }) end, { desc = 'Surround' })
vim.keymap.set('x', 's', function() require('which-key').show({ keys = 's', mode = 'x', auto = true }) end, { desc = 'Surround' })

require('which-key').add { { '<leader>c', group = '[C]ode' } }

local function gh(repo) return 'https://github.com/' .. repo end

-- ============================================================
-- Plugins
-- ============================================================
require('which-key').add({ { '<leader>p', group = '[P]lugins' } })
vim.keymap.set('n', '<leader>pu', function() vim.pack.update() end, { desc = 'Plugins: update' })
vim.keymap.set('n', '<leader>pl', function() vim.print(vim.pack.get()) end, { desc = 'Plugins: list' })
vim.keymap.set('n', '<leader>pU', function() vim.pack.update(nil, { force = true }) end, { desc = 'Plugins: update (no review)' })

-- ============================================================
-- GitHub Copilot
-- ============================================================
vim.pack.add { { src = gh 'github/copilot.vim' } }
-- Key remappings for accepting Copilot suggestions
vim.g.copilot_no_tab_map = true
vim.keymap.set('i', '<C-y>', 'copilot#Accept("\\<CR>")', { silent = true, expr = true, replace_keycodes = false })
vim.keymap.set('i', '<C-l>', '<Plug>(copilot-accept-word)')
vim.keymap.set('i', '<C-j>', '<Plug>(copilot-accept-line)')
-- Enable or disable Copilot
vim.keymap.set('n', '<leader>cd', ':Copilot disable<CR>', { desc = '[D]isable Copilot' })
vim.keymap.set('n', '<leader>ce', ':Copilot enable<CR>', { desc = '[E]nable Copilot' })

-- ============================================================
-- Neo-tree
-- ============================================================
vim.pack.add {
  { src = gh 'nvim-neo-tree/neo-tree.nvim', version = vim.version.range '*' },
  gh 'nvim-lua/plenary.nvim',
  gh 'MunifTanjim/nui.nvim',
}
require('neo-tree').setup {
  filesystem = {
    filtered_items = {
      visible = true,
      hide_dotfiles = false,
      hide_gitignored = false,
    },
  },
}
vim.keymap.set('n', '<leader>e', ':Neotree<CR>', { silent = true, desc = 'File [E]xplorer' })

-- ============================================================
-- Treesitter context
-- ============================================================
vim.pack.add { gh 'nvim-treesitter/nvim-treesitter-context' }
require('treesitter-context').setup {}

-- ============================================================
-- Treesitter textobjects (main branch — required by new nvim-treesitter)
-- ============================================================
vim.pack.add { { src = gh 'nvim-treesitter/nvim-treesitter-textobjects', version = 'main' } }

local function select_obj(query)
  return function() require('nvim-treesitter-textobjects.select').select_textobject(query, 'textobjects') end
end
vim.keymap.set({ 'x', 'o' }, 'af', select_obj '@function.outer', { desc = 'Select outer function' })
vim.keymap.set({ 'x', 'o' }, 'if', select_obj '@function.inner', { desc = 'Select inner function' })
vim.keymap.set({ 'x', 'o' }, 'ac', select_obj '@class.outer', { desc = 'Select outer class' })
vim.keymap.set({ 'x', 'o' }, 'ic', select_obj '@class.inner', { desc = 'Select inner class' })
vim.keymap.set({ 'x', 'o' }, 'ai', select_obj '@conditional.outer', { desc = 'Select outer conditional' })
vim.keymap.set({ 'x', 'o' }, 'ii', select_obj '@conditional.inner', { desc = 'Select inner conditional' })
vim.keymap.set({ 'x', 'o' }, 'al', select_obj '@loop.outer', { desc = 'Select outer loop' })
vim.keymap.set({ 'x', 'o' }, 'il', select_obj '@loop.inner', { desc = 'Select inner loop' })

local function goto_next(query)
  return function() require('nvim-treesitter-textobjects.move').goto_next_start(query, 'textobjects') end
end
local function goto_prev(query)
  return function() require('nvim-treesitter-textobjects.move').goto_previous_start(query, 'textobjects') end
end
vim.keymap.set({ 'n', 'x', 'o' }, ']m', goto_next '@function.outer', { desc = 'Next outer method/function' })
vim.keymap.set({ 'n', 'x', 'o' }, ']f', goto_next '@function.outer', { desc = 'Next outer function' })
vim.keymap.set({ 'n', 'x', 'o' }, ']c', goto_next '@class.outer', { desc = 'Next outer class' })
vim.keymap.set({ 'n', 'x', 'o' }, ']i', goto_next '@conditional.outer', { desc = 'Next outer conditional' })
vim.keymap.set({ 'n', 'x', 'o' }, ']l', goto_next '@loop.outer', { desc = 'Next outer loop' })
vim.keymap.set({ 'n', 'x', 'o' }, '[m', goto_prev '@function.outer', { desc = 'Previous outer method/function' })
vim.keymap.set({ 'n', 'x', 'o' }, '[f', goto_prev '@function.outer', { desc = 'Previous outer function' })
vim.keymap.set({ 'n', 'x', 'o' }, '[c', goto_prev '@class.outer', { desc = 'Previous outer class' })
vim.keymap.set({ 'n', 'x', 'o' }, '[i', goto_prev '@conditional.outer', { desc = 'Previous outer conditional' })
vim.keymap.set({ 'n', 'x', 'o' }, '[l', goto_prev '@loop.outer', { desc = 'Previous outer loop' })

-- ============================================================
-- Lualine
-- ============================================================
vim.pack.add { gh 'nvim-lualine/lualine.nvim' }
require('lualine').setup {
  options = {
    theme = 'gruvbox',
    section_separators = { left = '', right = '' },
    component_separators = { left = '', right = '' },
    -- always_show_tabline = false,
  },
  sections = {
    lualine_a = { 'mode' },
    lualine_b = { 'branch', 'diff', 'diagnostics' },
    lualine_c = { { 'filename', path = 1 } },
    lualine_x = { 'encoding', 'fileformat', 'filetype' },
    lualine_y = { 'progress' },
    lualine_z = { 'location' },
  },
  inactive_sections = {
    lualine_a = {},
    lualine_b = {},
    lualine_c = { 'filename' },
    lualine_x = { 'location' },
    lualine_y = {},
    lualine_z = {},
  },
  tabline = {
    lualine_a = {
      {
        'buffers',
        show_filename_only = true,
        show_modified_status = true,
        mode = 0,
        symbols = {
          modified = ' ●',
          alternate_file = '',
          directory = '',
        },
      },
    },
    lualine_z = { 'tabs' },
  },
}

-- vim.go.tabline = "%!v:lua.require'lualine'.tabline()"

-- ============================================================
-- git-blame
-- ============================================================
vim.pack.add { gh 'f-person/git-blame.nvim' }
require('gitblame').setup {
  enabled = false,
  message_template = ' <author> • <date> • <summary>',
  date_format = '%r',
  virtual_text_column = 1,
}
vim.keymap.set('n', '<leader>cb', ':GitBlameToggle<CR>', { silent = true, desc = 'Toggle Git [B]lame' })
vim.keymap.set('n', '<leader>cc', ':GitBlameCopyCommitURL<CR>', { silent = true, desc = '[C]opy commit URL' })
