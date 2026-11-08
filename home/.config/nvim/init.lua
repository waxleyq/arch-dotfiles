os.execute("stty -ixon") 

vim.notify = function(msg, log_level)
    if log_level == vim.log.levels.WARN then return end
    print(msg)
end

vim.opt.shortmess:append("IWA") 

vim.opt.langmap = 'ФИСВУАПРШОЛДЬТЩЗЙКЫЕГМЦЧНЯ;ABCDEFGHIJKLMNOPQRSTUVWXYZ,фисвуапршолдьтщзйкыегмцчня;abcdefghijklmnopqrstuvwxyz'

vim.opt.mouse = 'a'
vim.opt.clipboard = 'unnamedplus'
vim.opt.termguicolors = true
vim.opt.number = true
vim.opt.showmode = false
vim.opt.swapfile = false
vim.opt.laststatus = 3
vim.opt.cmdheight = 0
vim.opt.ruler = false
vim.opt.fillchars = { horiz = '─', horizdown = '┬', horizup = '┴', vert = '│', vertleft = '┤', vertright = '├', verthoriz = '┼', eob = ' ' }
vim.opt.keymodel = 'startsel,stopsel'
vim.opt.selection = 'exclusive'

vim.opt.path:append("**")
vim.opt.wildmenu = true
vim.opt.wildmode = "longest:full,full"

local map = vim.keymap.set
local function dual_map(mode, combo_eng, combo_rus, command)
    map(mode, combo_eng, command)
    map(mode, combo_rus, command)
end

dual_map({'i', 'n', 'v', 's', 'x'}, '<C-s>', '<C-ы>', '<Cmd>w<CR><Cmd>startinsert<CR>')
dual_map({'v', 's', 'x'}, '<C-c>', '<C-с>', '"+y')
dual_map({'v', 's', 'x'}, '<C-x>', '<C-ч>', '"+d')
dual_map({'i', 'c'}, '<C-v>', '<C-м>', '<C-r>+')
dual_map({'n', 'v', 's', 'x'}, '<C-v>', '<C-м>', '"+p')
dual_map({'i', 'n', 'v', 's', 'x'}, '<C-z>', '<C-я>', '<Cmd>u<CR>')
dual_map({'i', 'n', 'v', 's', 'x'}, '<C-a>', '<C-ф>', '<Esc>ggVG')
dual_map({'i', 'n', 'v', 's', 'x'}, '<C-f>', '<C-а>', '<PageDown>')
dual_map({'i', 'n', 'v', 's', 'x'}, '<C-e>', '<C-у>', '<Cmd>NvimTreeFocus<CR>')
dual_map({'i', 'n', 'v', 's', 'x'}, '<C-b>', '<C-и>', '<Cmd>NvimTreeToggle<CR>')
map({'i', 'n', 'v', 's', 'x'}, '<A-Left>', '<Cmd>wincmd h<CR>')
map({'i', 'n', 'v', 's', 'x'}, '<A-Right>', '<Cmd>wincmd l<CR>')
map('n', '<Esc>', 'i', { noremap = true, silent = true })
map({'v', 's', 'x'}, '<BS>', 'd')
map({'v', 's', 'x'}, '<Del>', 'd')

dual_map({'n', 'i'}, '<C-p>', '<C-з>', '<Esc>:find <Right>')

map({'n', 'i'}, '<F9>', "<Cmd>lua require'dap'.toggle_breakpoint()<CR>")
map({'n', 'i'}, '<F10>', "<Cmd>lua require'dap'.step_over()<CR>")
map({'n', 'i'}, '<F11>', "<Cmd>lua require'dap'.step_into()<CR>")
map({'n', 'i'}, '<F12>', "<Cmd>lua require'dap'.continue()<CR>")

local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not vim.loop.fs_stat(lazypath) then
  vim.fn.system({"git", "clone", "--filter=blob:none", "https://github.com/folke/lazy.nvim.git", "--branch=stable", lazypath})
end
vim.opt.rtp:prepend(lazypath)

vim.api.nvim_create_autocmd("ColorScheme", {
  pattern = "catppuccin*",
  callback = function()
    vim.api.nvim_set_hl(0, "LualineIdeFolder", { bg = '#a6e3a1', fg = '#11111b', bold = true })
    vim.api.nvim_set_hl(0, "LualineIdeCode", { bg = '#89b4fa', fg = '#11111b', bold = true })
    vim.api.nvim_set_hl(0, "LualineIdeArchive", { bg = '#f38ba8', fg = '#11111b', bold = true })
    vim.api.nvim_set_hl(0, "LualineIdeUnknown", { bg = '#cba6f7', fg = '#11111b', bold = true })
    
    local transparent_groups = { 
        "Normal", "NormalFloat", "StatusLine", "StatusLineNC", "SignColumn", 
        "EndOfBuffer", "MsgArea", "NvimTreeNormal"
    }
    for _, group in ipairs(transparent_groups) do
        vim.api.nvim_set_hl(0, group, { bg = "none", ctermbg = "none" })
    end
    vim.api.nvim_set_hl(0, "WinSeparator", { fg = "#45475a", bg = "none" })
    vim.api.nvim_set_hl(0, "NvimTreeWinSeparator", { fg = "#45475a", bg = "none" })
  end,
})

require("lazy").setup({
  { 
    "catppuccin/nvim", 
    name = "catppuccin", 
    priority = 1000,
    config = function()
      require("catppuccin").setup({
        transparent_background = true,
        integrations = { 
          nvimtree = true, mason = true, cmp = true, treesitter = true, gitsigns = true, dap = true
        }
      })
      vim.cmd.colorscheme "catppuccin"
    end
  },
  { 
    "nvim-tree/nvim-tree.lua", 
    dependencies = { "nvim-tree/nvim-web-devicons" }, 
    config = function() 
      require("nvim-tree").setup({ view = { width = 30 }, actions = { open_file = { window_picker = { enable = false } } } }) 
    end 
  },
  {
    "nvim-treesitter/nvim-treesitter",
    build = ":TSUpdate",
    lazy = false,
    config = function()
      local status_ok, ts_config = pcall(require, "nvim-treesitter.configs")
      if not status_ok then return end
      ts_config.setup({
        ensure_installed = { "python", "lua", "vim", "vimdoc" },
        highlight = { enable = true, additional_vim_regex_highlighting = false },
      })
    end
  },
  { "williamboman/mason.nvim", config = true },
  { "williamboman/mason-lspconfig.nvim" },
  { "neovim/nvim-lspconfig" },
  { 
    "hrsh7th/nvim-cmp", 
    dependencies = { "hrsh7th/cmp-nvim-lsp", "hrsh7th/cmp-buffer", "hrsh7th/cmp-path" },
    config = function()
      local cmp = require('cmp')
      cmp.setup({
        mapping = cmp.mapping.preset.insert({
          ['<C-Space>'] = cmp.mapping.complete(),
          ['<CR>'] = cmp.mapping.confirm({ select = true }),
          ['<Tab>'] = cmp.mapping.select_next_item(),
          ['<S-Tab>'] = cmp.mapping.select_prev_item(),
        }),
        sources = cmp.config.sources({ { name = 'nvim_lsp' }, { name = 'path' }, { name = 'buffer' } })
      })
    end
  },
  { "windwp/nvim-autopairs", event = "InsertEnter", config = true },
  { "lewis6991/gitsigns.nvim", config = true },
  {
    "mfussenegger/nvim-dap",
    dependencies = { "mfussenegger/nvim-dap-python" },
    config = function()
      local path = vim.fn.expand("~/.local/share/nvim/mason/packages/debugpy/venv/bin/python")
      require('dap-python').setup(path)
    end
  },
  {
    "nvim-lualine/lualine.nvim",
    dependencies = { "nvim-tree/nvim-web-devicons" },
    config = function()
      local code_ft = { python = true, lua = true, c = true, cpp = true, go = true, rust = true, javascript = true, typescript = true, html = true, css = true, sh = true, bash = true, vim = true }
      local archive_ft = { zip = true, tar = true, gzip = true, bzip2 = true, gzip2 = true, rar = true, ['7z'] = true }

      local function get_custom_type()
        local ft = vim.bo.filetype
        if ft == "NvimTree" then return "FOLDER"
        elseif ft == "" or ft == "text" then return "UNK. FILE"
        else return string.upper(ft) end
      end

      local function get_custom_color()
        local ft = vim.bo.filetype
        if ft == "NvimTree" then return "LualineIdeFolder"
        elseif code_ft[ft] then return "LualineIdeCode"
        elseif archive_ft[ft] then return "LualineIdeArchive"
        else return "LualineIdeUnknown" end
      end

      require('lualine').setup({
        options = { theme = 'catppuccin', component_separators = '', section_separators = '', globalstatus = true },
        sections = {
          lualine_a = { { get_custom_type, color = get_custom_color } },
          lualine_b = {'branch', 'diff', 'diagnostics'},
          lualine_c = {}, lualine_x = {}, lualine_y = {},
          lualine_z = {'location'}
        }
      })
    end
  }
})

local signs = { Error = " ", Warn = " ", Hint = "󰌵 ", Info = " " }
for type, icon in pairs(signs) do
  local hl = "DiagnosticSign" .. type
  vim.fn.sign_define(hl, { text = icon, texthl = hl, numhl = hl })
end

vim.diagnostic.config({ virtual_text = { prefix = '●' }, update_in_insert = true })

require("mason-lspconfig").setup({ ensure_installed = { "pyright" } })
require('lspconfig').pyright.setup({ capabilities = require('cmp_nvim_lsp').default_capabilities() })

vim.api.nvim_create_autocmd({"BufEnter", "BufWinEnter", "WinEnter", "CmdlineLeave", "ModeChanged"}, {
  pattern = "*",
  callback = function()
    vim.schedule(function()
      local ft = vim.bo.filetype
      local buftype = vim.bo.buftype
      local mode = vim.api.nvim_get_mode().mode

      if ft == "NvimTree" or ft == "lazy" or ft == "mason" or buftype == "terminal" then
        if mode == 'i' or mode == 'v' or mode == 's' then vim.cmd('stopinsert') end
        return
      end

      if buftype == "" and mode ~= 'i' and mode ~= 'v' and mode ~= 's' and mode ~= 'S' and mode ~= 'x' then
        vim.cmd('startinsert')
      end
    end)
  end,
})

map({'n', 'i', 'v', 's', 'x'}, '<F5>', '<Cmd>w<CR><Cmd>belowright split | terminal python3 %<CR>')
