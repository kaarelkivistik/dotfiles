-- Minimal, single-file Neovim config. Plugins are managed by lazy.nvim and
-- installed automatically on first start (needs git + network).

vim.g.mapleader = " "
vim.g.maplocalleader = " "

-- Options ---------------------------------------------------------------------
local opt = vim.opt
opt.number = true
opt.relativenumber = true
opt.mouse = "a"
opt.ignorecase = true
opt.smartcase = true
opt.signcolumn = "yes"
opt.cursorline = true
opt.scrolloff = 8
opt.splitright = true
opt.splitbelow = true
opt.undofile = true
opt.updatetime = 250
opt.timeoutlen = 400
opt.inccommand = "split"
opt.termguicolors = true
opt.expandtab = true
opt.shiftwidth = 4
opt.tabstop = 4
opt.breakindent = true
opt.list = true
opt.listchars = { tab = "» ", trail = "·", nbsp = "␣" }

-- Keymaps ---------------------------------------------------------------------
local map = vim.keymap.set
-- The system clipboard is only touched through <leader>y/p, so d, x and c keep
-- their vim behaviour without clobbering it. Over ssh this goes via OSC 52.
map({ "n", "x" }, "<leader>y", '"+y', { desc = "Yank to clipboard" })
map("n", "<leader>Y", '"+y$', { desc = "Yank to end of line to clipboard" })
map({ "n", "x" }, "<leader>p", '"+p', { desc = "Paste clipboard after" })
map({ "n", "x" }, "<leader>P", '"+P', { desc = "Paste clipboard before" })
map("n", "<Esc>", "<cmd>nohlsearch<CR>")
map("n", "<leader>w", "<cmd>write<CR>", { desc = "Save" })
map("n", "<leader>q", "<cmd>quit<CR>", { desc = "Quit" })
map("n", "<C-h>", "<C-w>h", { desc = "Window left" })
map("n", "<C-j>", "<C-w>j", { desc = "Window down" })
map("n", "<C-k>", "<C-w>k", { desc = "Window up" })
map("n", "<C-l>", "<C-w>l", { desc = "Window right" })
map("v", "<", "<gv")
map("v", ">", ">gv")
map("n", "[d", function() vim.diagnostic.jump({ count = -1, float = true }) end, { desc = "Prev diagnostic" })
map("n", "]d", function() vim.diagnostic.jump({ count = 1, float = true }) end, { desc = "Next diagnostic" })

vim.api.nvim_create_autocmd("TextYankPost", {
  desc = "Highlight yanked text",
  callback = function() vim.hl.on_yank() end,
})

-- Nvim only reads the terminal background at startup, so on macOS re-check the
-- system appearance on focus. Changing 'background' reloads the colorscheme.
if vim.fn.has("mac") == 1 then
  vim.api.nvim_create_autocmd("FocusGained", {
    desc = "Follow the macOS light/dark appearance",
    callback = function()
      vim.system({ "defaults", "read", "-g", "AppleInterfaceStyle" }, { text = true }, function(res)
        local bg = (res.stdout or ""):match("Dark") and "dark" or "light"
        vim.schedule(function()
          if vim.o.background ~= bg then vim.o.background = bg end
        end)
      end)
    end,
  })
end

-- Plugins ---------------------------------------------------------------------
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not vim.uv.fs_stat(lazypath) then
  if vim.fn.executable("git") == 0 then
    vim.notify("git not found: skipping plugins", vim.log.levels.WARN)
    vim.cmd.colorscheme("habamax")
    return
  end
  vim.fn.system({ "git", "clone", "--filter=blob:none", "--branch=v11.17.5",
    "https://github.com/folke/lazy.nvim.git", lazypath })
end
opt.rtp:prepend(lazypath)

require("lazy").setup({
  {
    -- Light or dark follows 'background', set from the terminal on startup.
    "maxmx03/solarized.nvim",
    lazy = false,
    priority = 1000,
    config = function()
      require("solarized").setup({})
      vim.cmd.colorscheme("solarized")
    end,
  },
  {
    -- Fuzzy finding powered by the fzf binary installed by install.sh.
    "ibhagwan/fzf-lua",
    cmd = "FzfLua",
    opts = { defaults = { file_icons = false } },
    keys = {
      { "<leader>ff", "<cmd>FzfLua files<CR>", desc = "Find files" },
      { "<leader>fg", "<cmd>FzfLua live_grep<CR>", desc = "Grep" },
      { "<leader>fb", "<cmd>FzfLua buffers<CR>", desc = "Buffers" },
      { "<leader>fr", "<cmd>FzfLua oldfiles<CR>", desc = "Recent files" },
      { "<leader>fh", "<cmd>FzfLua helptags<CR>", desc = "Help" },
      { "<leader>fk", "<cmd>FzfLua keymaps<CR>", desc = "Keymaps" },
      { "<leader>/", "<cmd>FzfLua grep_curbuf<CR>", desc = "Search buffer" },
      { "<leader><leader>", "<cmd>FzfLua resume<CR>", desc = "Resume last search" },
    },
  },
  {
    -- Sidebar file tree. Plain-text glyphs so it reads fine without a Nerd Font.
    "nvim-tree/nvim-tree.lua",
    cmd = { "NvimTreeToggle", "NvimTreeFindFile" },
    keys = {
      { "<leader>e", "<cmd>NvimTreeToggle<CR>", desc = "File tree" },
      { "<leader>E", "<cmd>NvimTreeFindFile<CR>", desc = "Reveal file in tree" },
    },
    opts = {
      view = { width = 35 },
      renderer = {
        group_empty = true,
        icons = {
          show = { file = false, folder = false, folder_arrow = true, git = true },
          glyphs = {
            folder = { arrow_closed = "▸", arrow_open = "▾" },
            git = {
              unstaged = "M", staged = "S", unmerged = "U", renamed = "R",
              untracked = "?", deleted = "D", ignored = "!",
            },
          },
        },
      },
      filters = { dotfiles = false },
      -- Hide non-matching folders too while the live filter (f) is active.
      live_filter = { always_show_folders = false },
    },
  },
  {
    "lewis6991/gitsigns.nvim",
    event = { "BufReadPre", "BufNewFile" },
    opts = {},
  },
  {
    -- Shows available keybindings as you type (try pressing <space>).
    "folke/which-key.nvim",
    event = "VeryLazy",
    opts = { icons = { mappings = false } },
  },
}, {
  -- Plain icons: servers usually aren't viewed through a Nerd Font.
  ui = {
    icons = {
      cmd = "⌘", config = "🛠", event = "📅", ft = "📂", init = "⚙",
      keys = "🗝", plugin = "🔌", runtime = "💻", require = "🌙",
      source = "📄", start = "🚀", task = "📌", lazy = "💤 ",
    },
  },
  checker = { enabled = false },
  change_detection = { notify = false },
})
