vim.g.mapleader = " "
vim.opt.clipboard = "unnamedplus"
vim.keymap.set("n", "s", "v", { noremap = true })
vim.keymap.set("n", "v", "p", { noremap = true })
vim.keymap.set("v", "c", "y", { noremap = true })
vim.keymap.set("v", "<C-c>", "y", { noremap = true })
vim.keymap.set("n", "<C-v>", "p", { noremap = true })
vim.keymap.set("v", "<C-v>", "p", { noremap = true })
vim.keymap.set("i", "<C-v>", "<C-r>+", { noremap = true })
vim.keymap.set("n", "<C-z>", "u", { noremap = true })
vim.keymap.set("i", "<C-z>", "<C-o>u", { noremap = true })
vim.keymap.set("v", "v", "p", { noremap = true })

-- lazy.nvim plugin manager
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not vim.loop.fs_stat(lazypath) then
  vim.fn.system({ "git", "clone", "--filter=blob:none",
    "https://github.com/folke/lazy.nvim.git", "--branch=stable", lazypath })
end
vim.opt.rtp:prepend(lazypath)

require("lazy").setup({
  {
    "catppuccin/nvim",
    name = "catppuccin",
    priority = 1000,
    config = function()
      require("catppuccin").setup({ flavour = "frappe" })
    end,
  },
  {
    "ellisonleao/gruvbox.nvim",
    priority = 1000,
    config = function()
      require("gruvbox").setup({ contrast = "soft" })
      vim.opt.background = "dark"
    end,
  },
  {
    "rose-pine/neovim",
    name = "rose-pine",
    priority = 1000,
    config = function()
      require("rose-pine").setup()
    end,
  },
  {
    "folke/tokyonight.nvim",
    priority = 1000,
    config = function()
      require("tokyonight").setup({ style = "night" })
    end,
  },
  {
    "nvim-telescope/telescope.nvim",
    dependencies = { "nvim-lua/plenary.nvim" },
    keys = {
      { "<leader>ff", "<cmd>Telescope find_files<cr>" },
      { "<leader>fg", "<cmd>Telescope live_grep<cr>" },
      { "<leader>fb", "<cmd>Telescope buffers<cr>" },
    },
  },
  {
    "nvim-treesitter/nvim-treesitter",
    build = ":TSUpdate",
    config = function()
      require("nvim-treesitter").setup({
        auto_install = true,
        highlight = { enable = true },
        indent = { enable = true },
      })
    end,
  },
})

local themes = { "catppuccin", "gruvbox", "rose-pine", "tokyonight" }
math.randomseed(os.time() + vim.fn.getpid())

local cache = vim.fn.stdpath("cache") .. "/last_theme"
local last = ""
local f = io.open(cache, "r")
if f then last = f:read("*l"); f:close() end

local choices = {}
for _, t in ipairs(themes) do
  if t ~= last then choices[#choices + 1] = t end
end

local chosen = choices[math.random(#choices)]
vim.cmd.colorscheme(chosen)

local w = io.open(cache, "w")
if w then w:write(chosen); w:close() end
