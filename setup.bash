#!/bin/bash
set -e
echo "正在创建 Neovim 配置..."
mkdir -p ~/.config/nvim/lua/plugins

cat > ~/.config/nvim/init.lua << 'EOF_INIT'
-- ~/.config/nvim/init.lua
-- Neovim 配置入口:C/C++ / Python 开发,追求 VSCode 般的丝滑体验

-------------------------------------------------
-- 基础设置
-------------------------------------------------
vim.g.mapleader = " "
vim.g.maplocalleader = " "

local opt = vim.opt
opt.number = true
opt.relativenumber = true
opt.mouse = "a"
opt.clipboard = "unnamedplus"       -- 与系统剪贴板共享
opt.breakindent = true
opt.undofile = true
opt.ignorecase = true
opt.smartcase = true
opt.signcolumn = "yes"
opt.updatetime = 250
opt.timeoutlen = 300
opt.splitright = true
opt.splitbelow = true
opt.termguicolors = true
opt.tabstop = 4
opt.shiftwidth = 4
opt.expandtab = true
opt.wrap = false
opt.scrolloff = 8
opt.cursorline = true
opt.completeopt = "menuone,noselect"

-------------------------------------------------
-- 安装 lazy.nvim(插件管理器)
-------------------------------------------------
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not vim.loop.fs_stat(lazypath) then
  vim.fn.system({
    "git", "clone", "--filter=blob:none",
    "https://github.com/folke/lazy.nvim.git",
    "--branch=stable",
    lazypath,
  })
end
vim.opt.rtp:prepend(lazypath)

require("lazy").setup("plugins", {
  install = { colorscheme = { "tokyonight" } },
  checker = { enabled = false },
})

-------------------------------------------------
-- 常用按键映射
-------------------------------------------------
local map = vim.keymap.set

map("n", "<leader>e", ":Neotree toggle<CR>", { desc = "文件树" })
map("n", "<C-h>", "<C-w>h", { desc = "焦点左窗口" })
map("n", "<C-l>", "<C-w>l", { desc = "焦点右窗口" })
map("n", "<C-j>", "<C-w>j", { desc = "焦点下窗口" })
map("n", "<C-k>", "<C-w>k", { desc = "焦点上窗口" })
map("n", "<leader>w", ":w<CR>", { desc = "保存" })
map("n", "<leader>q", ":q<CR>", { desc = "关闭" })
EOF_INIT

cat > ~/.config/nvim/lua/plugins/ui.lua << 'EOF_UI'
return {
  -- 主题
  {
    "folke/tokyonight.nvim",
    priority = 1000,
    config = function()
      vim.cmd.colorscheme("tokyonight-storm")
    end,
  },

  -- 状态栏(类似 VSCode 底部状态栏)
  {
    "nvim-lualine/lualine.nvim",
    dependencies = { "nvim-tree/nvim-web-devicons" },
    config = function()
      require("lualine").setup({ options = { theme = "tokyonight" } })
    end,
  },

  -- 文件树(类似 VSCode 侧边栏)
  {
    "nvim-neo-tree/neo-tree.nvim",
    branch = "v3.x",
    dependencies = {
      "nvim-lua/plenary.nvim",
      "nvim-tree/nvim-web-devicons",
      "MunifTanjim/nui.nvim",
    },
  },

  -- 顶部 buffer 标签栏(类似 VSCode 文件标签页)
  {
    "akinsho/bufferline.nvim",
    version = "*",
    dependencies = "nvim-tree/nvim-web-devicons",
    config = function()
      require("bufferline").setup({})
    end,
  },

  -- 缩进参考线
  { "lukas-reineke/indent-blankline.nvim", main = "ibl", opts = {} },

  -- Git 改动标记(类似 VSCode 左侧的改动竖线)
  {
    "lewis6991/gitsigns.nvim",
    config = function()
      require("gitsigns").setup()
    end,
  },
}
EOF_UI

cat > ~/.config/nvim/lua/plugins/lsp.lua << 'EOF_LSP'
return {
  -- Mason:自动安装 LSP server / formatter / debugger,不需要手动装 clangd 等
  {
    "williamboman/mason.nvim",
    config = function()
      require("mason").setup()
    end,
  },
  {
    "williamboman/mason-lspconfig.nvim",
    dependencies = { "mason.nvim" },
    config = function()
      require("mason-lspconfig").setup({
        -- clangd: C/C++   pyright: Python 类型检查/跳转   ruff: Python 快速 lint
        ensure_installed = { "clangd", "pyright", "ruff" },
      })
    end,
  },

  -- 核心 LSP 配置(新版 vim.lsp.config API,替代已废弃的 lspconfig.xxx.setup() 写法)
  {
    "neovim/nvim-lspconfig",
    dependencies = { "hrsh7th/cmp-nvim-lsp" },
    config = function()
      local capabilities = require("cmp_nvim_lsp").default_capabilities()

      -- C / C++
      vim.lsp.config("clangd", {
        capabilities = capabilities,
        cmd = { "clangd", "--background-index", "--clang-tidy", "--header-insertion=iwyu" },
      })

      -- Python:类型检查与跳转
      vim.lsp.config("pyright", { capabilities = capabilities })
      -- Python:快速 lint(比 pylint 快很多)
      vim.lsp.config("ruff", { capabilities = capabilities })

      -- 启用上面配置的三个 LSP server
      vim.lsp.enable({ "clangd", "pyright", "ruff" })

      -- 通用快捷键:光标悬停在函数/变量名上生效
      vim.api.nvim_create_autocmd("LspAttach", {
        callback = function(ev)
          local opts = { buffer = ev.buf }
          local map = vim.keymap.set
          map("n", "gd", vim.lsp.buf.definition, opts)       -- 跳转到定义
          map("n", "gr", vim.lsp.buf.references, opts)       -- 查找引用
          map("n", "K", vim.lsp.buf.hover, opts)             -- 悬浮文档
          map("n", "<leader>rn", vim.lsp.buf.rename, opts)   -- 重命名
          map("n", "<leader>ca", vim.lsp.buf.code_action, opts) -- 代码修复建议
          map("n", "<leader>f", function()
            vim.lsp.buf.format({ async = true })
          end, opts) -- 格式化
        end,
      })
    end,
  },

  -- 补全(类似 VSCode 的 IntelliSense 弹窗)
  {
    "hrsh7th/nvim-cmp",
    dependencies = {
      "hrsh7th/cmp-nvim-lsp",
      "hrsh7th/cmp-buffer",
      "hrsh7th/cmp-path",
      "L3MON4D3/LuaSnip",
      "saadparwaiz1/cmp_luasnip",
    },
    config = function()
      local cmp = require("cmp")
      cmp.setup({
        snippet = {
          expand = function(args)
            require("luasnip").lsp_expand(args.body)
          end,
        },
        mapping = cmp.mapping.preset.insert({
          ["<C-Space>"] = cmp.mapping.complete(),
          ["<CR>"] = cmp.mapping.confirm({ select = true }),
          ["<Tab>"] = cmp.mapping.select_next_item(),
          ["<S-Tab>"] = cmp.mapping.select_prev_item(),
        }),
        sources = cmp.config.sources({
          { name = "nvim_lsp" },
          { name = "luasnip" },
          { name = "path" },
        }, {
          { name = "buffer" },
        }),
      })
    end,
  },

  -- 语法高亮 / 更智能的代码结构解析
  {
    "nvim-treesitter/nvim-treesitter",
    branch = "master", -- 锁定旧分支,新的 main 分支移除了 configs.setup() 老写法
    build = ":TSUpdate",
    config = function()
      require("nvim-treesitter.configs").setup({
        ensure_installed = { "c", "cpp", "python", "lua", "vim", "bash", "markdown" },
        highlight = { enable = true },
        indent = { enable = true },
      })
    end,
  },

  -- 错误/警告列表(类似 VSCode 的 Problems 面板)
  {
    "folke/trouble.nvim",
    dependencies = { "nvim-tree/nvim-web-devicons" },
    cmd = "Trouble",
    keys = { { "<leader>xx", "<cmd>Trouble diagnostics toggle<cr>", desc = "诊断列表" } },
  },
}
EOF_LSP

cat > ~/.config/nvim/lua/plugins/telescope.lua << 'EOF_TELESCOPE'
return {
  "nvim-telescope/telescope.nvim",
  branch = "0.1.x",
  dependencies = { "nvim-lua/plenary.nvim" },
  config = function()
    local builtin = require("telescope.builtin")
    local map = vim.keymap.set
    map("n", "<leader>ff", builtin.find_files, { desc = "搜索文件 (类似 Cmd+P)" })
    map("n", "<leader>fg", builtin.live_grep, { desc = "全局搜索文本内容" })
    map("n", "<leader>fb", builtin.buffers, { desc = "已打开文件列表" })
    map("n", "<leader>fd", builtin.diagnostics, { desc = "全部诊断信息" })
  end,
}
EOF_TELESCOPE

cat > ~/.config/nvim/lua/plugins/debug.lua << 'EOF_DEBUG'
return {
  -- DAP 核心
  {
    "mfussenegger/nvim-dap",
    dependencies = {
      "rcarriga/nvim-dap-ui",
      "nvim-neotest/nvim-nio",
      "mfussenegger/nvim-dap-python", -- Python 调试适配器
      "jay-babu/mason-nvim-dap.nvim",
    },
    config = function()
      local dap = require("dap")
      local dapui = require("dapui")

      dapui.setup()
      require("mason-nvim-dap").setup({
        ensure_installed = { "codelldb", "debugpy" }, -- codelldb: C/C++  debugpy: Python
        automatic_installation = true,
      })

      -- Python 调试
      require("dap-python").setup("python3")

      -- C/C++ 调试(用 codelldb,mason 安装后自动配置路径)
      local codelldb_path = vim.fn.stdpath("data") .. "/mason/bin/codelldb"
      dap.adapters.codelldb = {
        type = "server",
        port = "${port}",
        executable = {
          command = codelldb_path,
          args = { "--port", "${port}" },
        },
      }
      dap.configurations.cpp = {
        {
          name = "运行可执行文件",
          type = "codelldb",
          request = "launch",
          program = function()
            return vim.fn.input("可执行文件路径: ", vim.fn.getcwd() .. "/", "file")
          end,
          cwd = "${workspaceFolder}",
          stopOnEntry = false,
        },
      }
      dap.configurations.c = dap.configurations.cpp

      -- 调试时自动打开/关闭 UI 面板(变量、堆栈、断点)
      dap.listeners.after.event_initialized["dapui_config"] = function()
        dapui.open()
      end
      dap.listeners.before.event_terminated["dapui_config"] = function()
        dapui.close()
      end
      dap.listeners.before.event_exited["dapui_config"] = function()
        dapui.close()
      end

      -- 调试快捷键(与 VSCode 一致的 F 键)
      local map = vim.keymap.set
      map("n", "<F5>", dap.continue, { desc = "开始/继续调试" })
      map("n", "<F10>", dap.step_over, { desc = "单步跳过" })
      map("n", "<F11>", dap.step_into, { desc = "单步进入" })
      map("n", "<F12>", dap.step_out, { desc = "单步跳出" })
      map("n", "<leader>b", dap.toggle_breakpoint, { desc = "切换断点" })
      map("n", "<leader>du", dapui.toggle, { desc = "调试面板" })
    end,
  },
}
EOF_DEBUG

cat > ~/.config/nvim/lua/plugins/editing.lua << 'EOF_EDITING'
return {
  -- 自动补全括号/引号
  {
    "windwp/nvim-autopairs",
    config = function()
      require("nvim-autopairs").setup({})
    end,
  },

  -- 快捷注释(gcc 注释当前行,gc 可视化模式下注释选中块)
  {
    "numToStr/Comment.nvim",
    config = function()
      require("Comment").setup()
    end,
  },

  -- 按键提示面板(忘记快捷键时按 <leader> 会弹出提示)
  {
    "folke/which-key.nvim",
    event = "VeryLazy",
    config = function()
      require("which-key").setup({})
    end,
  },

  -- 自动括号/标签补全后跳转提示
  { "windwp/nvim-ts-autotag" },
}
EOF_EDITING

echo "配置创建完成!运行 nvim 打开即可自动安装插件。"
