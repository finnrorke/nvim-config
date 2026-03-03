-- Neovim config using lazy.nvim with full IDE features

-- Leader key
vim.g.mapleader = " "  -- Space as leader
vim.g.maplocalleader = " "
vim.opt.termguicolors = true

local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not vim.loop.fs_stat(lazypath) then
  vim.fn.system({
    "git",
    "clone",
    "--filter=blob:none",
    "https://github.com/folke/lazy.nvim.git",
    lazypath,
  })
end
vim.opt.rtp:prepend(lazypath)

require("lazy").setup({

  -- THEME: Dracula
  {
    "Mofiqul/dracula.nvim",
    lazy = false,
    priority = 1000,
    config = function()
      vim.cmd([[colorscheme dracula]])
    end
  },

  -- LSP
  { "neovim/nvim-lspconfig" },
  {
    "williamboman/mason.nvim",
    config = function()
      require("mason").setup()
    end
  },
  {
    "williamboman/mason-lspconfig.nvim",
    config = function()
      require("mason-lspconfig").setup({
        ensure_installed = { "terraformls", "pyright", "clangd" },
      })
    end
  },
  {
    "hashivim/vim-terraform",
    ft = { "terraform", "hcl" },
    config = function()
      vim.g.terraform_fmt_on_save = 1
      vim.g.terraform_align = 1
    end,
  },
  -- Autocompletion
  { "hrsh7th/nvim-cmp" },
  { "hrsh7th/cmp-nvim-lsp" },
  { "hrsh7th/cmp-buffer" },
  { "hrsh7th/cmp-path" },
  { "L3MON4D3/LuaSnip" },
  { "rafamadriz/friendly-snippets" },
  { "onsails/lspkind-nvim" },

  -- Auto-close brackets + CMP integration
  {
    "windwp/nvim-autopairs",
    event = "InsertEnter",
    config = function()
      require("nvim-autopairs").setup({})
      local cmp_autopairs = require("nvim-autopairs.completion.cmp")
      local cmp = require("cmp")
      cmp.event:on("confirm_done", cmp_autopairs.on_confirm_done())
    end
  },

  -- Treesitter
  { "nvim-treesitter/nvim-treesitter", build = ":TSUpdate" },

  -- File Explorer (OIL)
  {
    "stevearc/oil.nvim",
    dependencies = { "nvim-tree/nvim-web-devicons" },
    config = function()
      require("oil").setup({
        default_file_explorer = true,
        view_options = { show_hidden = true },
      })
    end
  },

  -- Statusline
  { "nvim-lualine/lualine.nvim" },

  -- Bufferline UI
  { "akinsho/bufferline.nvim" },

  -- Git
  { "lewis6991/gitsigns.nvim" },
  { "tpope/vim-fugitive" },

  -- Fuzzy finder
  {
    "nvim-telescope/telescope.nvim",
    dependencies = { "nvim-lua/plenary.nvim" }
  },

  -- Debugging
  { "mfussenegger/nvim-dap" },

  -- Go support
  {
    "ray-x/go.nvim",
    dependencies = { "ray-x/guihua.lua", "neovim/nvim-lspconfig", "nvim-treesitter/nvim-treesitter" },
    config = function()
      require("go").setup({
        goimport = "gopls", -- use gopls for imports
        fillstruct = "gopls",
        gofmt = "gofmt",
        max_line_len = 120,
        tag_transform = false,
        test_runner = "go test",
        lsp_cfg = true,      -- false: do nothing
        lsp_on_attach = true,
        dap_debug = true,
        luasnip = true,
    	disable_defaults = true,  -- this preserves your own mappings
      })
    end,
    ft = { "go", "gomod" },
  },

  -- Python support
  {
    "mfussenegger/nvim-dap-python",
    ft = "python",
    config = function()
      local path = vim.fn.stdpath("data") .. "/mason/packages/debugpy/venv/bin/python"
      require("dap-python").setup(path)
    end
  },

  {
    "jose-elias-alvarez/null-ls.nvim",
    dependencies = { "nvim-lua/plenary.nvim" },
  },

  {
    "linux-cultist/venv-selector.nvim",
    dependencies = { "neovim/nvim-lspconfig", "nvim-telescope/telescope.nvim" },
    opts = {},
    event = "VeryLazy",
  },
})

-- Line numbers
vim.opt.number = true
vim.opt.relativenumber = true

-- Lualine
require("lualine").setup()

-- Bufferline
require("bufferline").setup{}

-- Gitsigns
require("gitsigns").setup()

require('nvim-treesitter.configs').setup({
  ensure_installed = { "lua", "rust", "python", "go", "c", "cpp", "hcl", "terraform" },
  highlight = { enable = true, additional_vim_regex_highlighting = false },
})

local home = vim.fn.expand("~")
local pyright_cmd = {
  home .. "/.local/share/nvim/mason/packages/pyright/node_modules/.bin/pyright-langserver",
  "--stdio",
}

local capabilities = require("cmp_nvim_lsp").default_capabilities()
vim.lsp.config.pyright = {
  name = "pyright",
  cmd = pyright_cmd,
  filetypes = { "python" },
  root_markers = {
    "pyproject.toml",
    "setup.py",
    "setup.cfg",
    "requirements.txt",
    "Pipfile",
  },
  settings = {
    python = {
      analysis = {
        typeCheckingMode = "basic",
        autoSearchPaths = true,
        diagnosticMode = "workspace",
        useLibraryCodeForTypes = true,
      },
    },
  },
}

vim.api.nvim_create_autocmd("FileType", {
  pattern = "python",
  callback = function(event)
    vim.lsp.start(vim.lsp.config.pyright, { bufnr = event.buf })
  end,
})
-- CMP Setup (VSCode/IntelliJ style autocomplete)

local cmp = require('cmp')
local luasnip = require('luasnip')

cmp.setup({
  preselect = cmp.PreselectMode.None,  -- No preselection
  snippet = {
    expand = function(args)
      luasnip.lsp_expand(args.body)
    end,
  },
  mapping = cmp.mapping.preset.insert({
    ['<Tab>'] = cmp.mapping(function(fallback)
      if cmp.visible() then
        cmp.select_next_item()  -- Use Tab to select next item
      else
        fallback()  -- Default behavior if no completion menu
      end
    end, {'i', 's'}),  -- 'i' for insert mode, 's' for select mode
    ['<Up>'] = cmp.mapping(function(fallback)
     	 fallback()
    end, { 'i', 'c' }),

	['<Down>'] = cmp.mapping(function(fallback)
  		fallback()
	end, { 'i', 'c' }),
    ['<CR>']  = cmp.mapping.confirm({ select = false }),  -- Use Enter to confirm selection (no auto-select)
    
    ['<C-d>'] = cmp.mapping.scroll_docs(-4),
    ['<C-f>'] = cmp.mapping.scroll_docs(4),
  }),
  sources = cmp.config.sources({
    { name = 'nvim_lsp' },
    { name = 'luasnip' },
    { name = 'buffer' },
    { name = 'path' },
  }),
  window = {
    completion = cmp.config.window.bordered(),
    documentation = cmp.config.window.bordered(),
  },
  formatting = {
    format = require('lspkind').cmp_format({
      mode = 'symbol_text',
      maxwidth = 50,
      ellipsis_char = '...',
    })
  },
  experimental = {
    ghost_text = true,  -- Enable ghost text
  },
})

-- Telescope keymaps
local builtin = require('telescope.builtin')

vim.api.nvim_create_autocmd("FileType", {
  pattern = "*",
  callback = function()
    local builtin = require('telescope.builtin')
    vim.keymap.set('n', '<leader>ff', builtin.find_files, { desc = "Find files", noremap = true, silent = true })
    vim.keymap.set('n', '<leader>fg', builtin.live_grep,  { desc = "Live grep", noremap = true, silent = true })
    vim.keymap.set('n', '<leader>fb', builtin.buffers,    { desc = "Buffers", noremap = true, silent = true })
    vim.keymap.set('n', '<leader>fh', builtin.help_tags,  { desc = "Help tags", noremap = true, silent = true })
  end
})

-- LSP keymaps
vim.keymap.set("n", "gd", vim.lsp.buf.definition, { desc = "Go to definition" })
vim.keymap.set("n", "gD", vim.lsp.buf.declaration, { desc = "Go to declaration" })
vim.keymap.set("n", "gi", vim.lsp.buf.implementation, { desc = "Go to implementation" })
vim.keymap.set("n", "gr", vim.lsp.buf.references, { desc = "List references" })
vim.keymap.set("n", "K", vim.lsp.buf.hover, { desc = "Show documentation" })
vim.keymap.set("n", "<leader>rn", vim.lsp.buf.rename, { desc = "Rename symbol" })

vim.keymap.set("n", "<leader>vs", ":VenvSelect<CR>", { desc = "Select virtualenv" })



vim.lsp.config.clangd = {
  name = "clangd",
  cmd = {
    "clangd",
    "--background-index",
    "--clang-tidy",
    "--completion-style=detailed",
    "--header-insertion=iwyu",
    "--fallback-style=llvm",
  },
  filetypes = { "c", "cpp", "objc", "objcpp", "cuda" },
  root_markers = {
    "compile_commands.json",
    "compile_flags.txt",
    ".git",
  },
  capabilities = capabilities,
}

vim.api.nvim_create_autocmd("FileType", {
  pattern = { "c", "cpp", "objc", "objcpp", "cuda" },
  callback = function(event)
    vim.lsp.start(vim.lsp.config.clangd, {
      bufnr = event.buf,
    })
  end,
})

vim.lsp.config.terraformls = {
  name = "terraformls",
  cmd = { "terraform-ls", "serve" },
  filetypes = { "terraform", "hcl", "tf" },
  root_markers = { ".terraform", ".git", "main.tf", "providers.tf", "versions.tf" },
  capabilities = capabilities,
}

vim.api.nvim_create_autocmd("FileType", {
  pattern = { "terraform", "hcl" },
  callback = function(event)
    vim.lsp.start(vim.lsp.config.terraformls, { bufnr = event.buf })
  end,
})

