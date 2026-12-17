{ ... }:

{
  programs.neovim = {
    enable = true;
    defaultEditor = true;
    viAlias = true;
    vimAlias = true;
    withPython3 = false;
    withRuby = false;
  };

  # Manage the editor configuration with the rest of Home Manager.
  xdg.configFile."nvim/init.lua" = {
    text = ''
      -- Options
      vim.opt.number = true
      vim.opt.relativenumber = true
      vim.opt.expandtab = true
      vim.opt.shiftwidth = 4
      vim.opt.tabstop = 4
      vim.opt.smartindent = true
      vim.opt.wrap = false
      vim.opt.scrolloff = 8
      vim.opt.signcolumn = "yes"
      vim.opt.cursorline = true
      vim.opt.foldlevel = 99
      vim.opt.foldlevelstart = 99
      vim.opt.timeoutlen = 400

      -- Leaders must be set before plugins create their mappings.
      vim.g.mapleader = " "
      vim.g.maplocalleader = " "

      -- bootstrap lazy.nvim
      local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
      if not vim.uv.fs_stat(lazypath) then
          vim.fn.system({ "git", "clone", "--filter=blob:none", "https://github.com/folke/lazy.nvim.git", lazypath })
      end
      vim.opt.rtp:prepend(lazypath)

      -- load Lazy.nvim and setup plugins
      require("lazy").setup({
          -- Colorscheme
          {
              "AlexvZyl/nordic.nvim",
              lazy = false,
              priority = 1000,
              config = function()
                  require("nordic").load()
              end,
          },

          -- Telescope for fuzzy finding
          { "nvim-telescope/telescope.nvim", dependencies = { "nvim-lua/plenary.nvim" } },

          -- Treesitter for better syntax highlighting
          { "nvim-treesitter/nvim-treesitter", build = ":TSUpdate" },

          -- Mason for managing LSP servers
          {
              "williamboman/mason.nvim",
              config = function()
                  require("mason").setup()
              end,
          },
          {
              "williamboman/mason-lspconfig.nvim",
              dependencies = {
                  "williamboman/mason.nvim",
                  "neovim/nvim-lspconfig",
                  "hrsh7th/cmp-nvim-lsp",
              },
              config = function()
                  local capabilities = require("cmp_nvim_lsp").default_capabilities()
                  local servers = { "pyright", "gopls", "rust_analyzer", "ts_ls", "eslint" }

                  for _, server in ipairs(servers) do
                      vim.lsp.config(server, { capabilities = capabilities })
                  end

                  require("mason-lspconfig").setup({
                      ensure_installed = servers,
                      automatic_enable = true,
                  })
              end,
          },
          {
              "WhoIsSethDaniel/mason-tool-installer.nvim",
              dependencies = { "williamboman/mason.nvim" },
              opts = {
                  ensure_installed = { "ruff", "stylua", "prettier" },
                  run_on_start = true,
              },
          },

          -- File tree
          {
              "nvim-neo-tree/neo-tree.nvim",
              branch = "v3.x",
              dependencies = {
                  "nvim-lua/plenary.nvim",
                  "nvim-tree/nvim-web-devicons",
                  "MunifTanjim/nui.nvim",
              },
              config = function()
                  require("neo-tree").setup({
                      filesystem = {
                          filtered_items = {
                              visible = true,
                              hide_dotfiles = false,
                              hide_gitignored = false,
                          },
                          follow_current_file = { enabled = true },
                      },
                  })
              end,
          },

          -- Debugger
          {
              "mfussenegger/nvim-dap",
              dependencies = {
                  "rcarriga/nvim-dap-ui",
                  "nvim-neotest/nvim-nio",
                  "mfussenegger/nvim-dap-python",
                  "leoluz/nvim-dap-go",
              },
              config = function()
                  local dap = require("dap")
                  local dapui = require("dapui")

                  dapui.setup()

                  -- Auto open/close UI
                  dap.listeners.after.event_initialized["dapui_config"] = function()
                      dapui.open()
                  end
                  dap.listeners.before.event_terminated["dapui_config"] = function()
                      dapui.close()
                  end
                  dap.listeners.before.event_exited["dapui_config"] = function()
                      dapui.close()
                  end

                  -- Python (uses debugpy)
                  require("dap-python").setup("python3")

                  -- Go (uses delve)
                  require("dap-go").setup()

                  -- Rust (uses codelldb via Mason)
                  dap.adapters.codelldb = {
                      type = "server",
                      port = "''${port}",
                      executable = {
                          command = vim.fn.stdpath("data") .. "/mason/bin/codelldb",
                          args = { "--port", "''${port}" },
                      },
                  }
                  dap.configurations.rust = {
                      {
                          name = "Launch",
                          type = "codelldb",
                          request = "launch",
                          program = function()
                              return vim.fn.input("Path to executable: ", vim.fn.getcwd() .. "/target/debug/", "file")
                          end,
                          cwd = "''${workspaceFolder}",
                      },
                  }
              end,
          },

          -- Formatting
          {
              "stevearc/conform.nvim",
              config = function()
                  local conform = require("conform")
                  conform.setup({
                      formatters_by_ft = {
                          python = { "ruff_format" },
                          go = { "gofmt" },
                          rust = { "rustfmt" },
                          lua = { "stylua" },
                          javascript = { "prettier" },
                          javascriptreact = { "prettier" },
                          typescript = { "prettier" },
                          typescriptreact = { "prettier" },
                          json = { "prettier" },
                          jsonc = { "prettier" },
                          yaml = { "prettier" },
                          markdown = { "prettier" },
                      },
                      format_on_save = {
                          timeout_ms = 1000,
                          lsp_format = "fallback",
                      },
                  })
              end,
          },

          -- Git signs in gutter
          {
              "lewis6991/gitsigns.nvim",
              config = function()
                  require("gitsigns").setup()
              end,
          },

          -- GitHub reviews and local diff inspection
          {
              "pwntester/octo.nvim",
              dependencies = {
                  "nvim-lua/plenary.nvim",
                  "nvim-telescope/telescope.nvim",
                  "nvim-tree/nvim-web-devicons",
              },
              opts = {},
          },
          { "sindrets/diffview.nvim" },

          -- Autopairs
          {
              "windwp/nvim-autopairs",
              event = "InsertEnter",
              config = function()
                  require("nvim-autopairs").setup()
              end,
          },

          -- Statusline
          {
              "nvim-lualine/lualine.nvim",
              dependencies = { "nvim-tree/nvim-web-devicons" },
              config = function()
                  require("lualine").setup()
              end,
          },

          -- Which-key for keybinding hints
          {
              "folke/which-key.nvim",
              event = "VeryLazy",
              config = function()
                  require("which-key").setup()
              end,
          },

          -- Commenting
          {
              "numToStr/Comment.nvim",
              config = function()
                  require("Comment").setup()
              end,
          },

          -- Diagnostic list
          {
              "folke/trouble.nvim",
              dependencies = { "nvim-tree/nvim-web-devicons" },
              config = function()
                  require("trouble").setup()
              end,
          },

          -- Quick file jumping
          {
              "ThePrimeagen/harpoon",
              branch = "harpoon2",
              dependencies = { "nvim-lua/plenary.nvim" },
              config = function()
                  require("harpoon"):setup()
              end,
          },

          -- Modern folding
          {
              "kevinhwang91/nvim-ufo",
              dependencies = { "kevinhwang91/promise-async" },
              config = function()
                  require("ufo").setup()
              end,
          },
          {
              "hrsh7th/nvim-cmp",
              dependencies = { "hrsh7th/cmp-nvim-lsp" },
              config = function()
                  local cmp = require("cmp")
                  cmp.setup({
                      sources = cmp.config.sources({
                          { name = "nvim_lsp" },
                      }),
                      mapping = cmp.mapping.preset.insert({
                          ["<C-Space>"] = cmp.mapping.complete(),
                          ["<C-e>"] = cmp.mapping.abort(),
                          ["<CR>"] = cmp.mapping.confirm({ select = true }),
                          ["<Tab>"] = cmp.mapping.select_next_item(),
                          ["<S-Tab>"] = cmp.mapping.select_prev_item(),
                      }),
                  })
              end,
          },
      })

      -- Keymaps
      local map = vim.keymap.set

      map("n", "<leader>fe", "<cmd>Neotree toggle current<cr>", { desc = "Toggle file tree" })

      -- Telescope
      map("n", "<leader>ff", function()
          require("telescope.builtin").find_files()
      end, { desc = "Find files" })
      map("n", "<leader>fg", function()
          require("telescope.builtin").live_grep()
      end, { desc = "Live grep" })
      map("n", "<leader>fb", function()
          require("telescope.builtin").buffers()
      end, { desc = "Find buffers" })
      map("n", "<leader>fh", function()
          require("telescope.builtin").help_tags()
      end, { desc = "Find help" })

      -- Formatting (the visual mapping formats only the selected range).
      map({ "n", "v" }, "<leader>cf", function()
          require("conform").format({
              async = true,
              lsp_format = "fallback",
          })
      end, { desc = "Format buffer or range" })

      -- LSP mappings are buffer-local and only exist where an LSP is attached.
      vim.api.nvim_create_autocmd("LspAttach", {
          group = vim.api.nvim_create_augroup("user_lsp_keymaps", { clear = true }),
          callback = function(event)
              local opts = { buffer = event.buf }
              local function hover_docs()
                  vim.lsp.buf.hover({ border = "rounded" })
              end
              local function signature_help()
                  vim.lsp.buf.signature_help({ border = "rounded" })
              end

              map("n", "gd", vim.lsp.buf.definition, vim.tbl_extend("force", opts, { desc = "Go to definition" }))
              map("n", "gr", vim.lsp.buf.references, vim.tbl_extend("force", opts, { desc = "Go to references" }))
              map("n", "<leader>lh", hover_docs, vim.tbl_extend("force", opts, { desc = "Hover documentation" }))
              map("n", "<leader>ls", signature_help, vim.tbl_extend("force", opts, { desc = "Function signature" }))
              map("n", "<leader>rn", vim.lsp.buf.rename, vim.tbl_extend("force", opts, { desc = "Rename symbol" }))
              map("n", "<leader>ca", vim.lsp.buf.code_action, vim.tbl_extend("force", opts, { desc = "Code action" }))
          end,
      })

      map("n", "<leader>ld", vim.diagnostic.open_float, { desc = "Line diagnostics" })
      map("n", "[d", function()
          vim.diagnostic.jump({ count = -1, float = true })
      end, { desc = "Previous diagnostic" })
      map("n", "]d", function()
          vim.diagnostic.jump({ count = 1, float = true })
      end, { desc = "Next diagnostic" })

      -- Gitsigns
      map("n", "<leader>gb", function()
          require("gitsigns").blame_line({ full = true })
      end, { desc = "Git blame line" })
      map("n", "<leader>gi", function()
          require("gitsigns").preview_hunk()
      end, { desc = "Preview git hunk" })
      map("n", "<leader>ga", function()
          require("gitsigns").stage_hunk()
      end, { desc = "Stage git hunk" })
      map("n", "<leader>gr", function()
          require("gitsigns").reset_hunk()
      end, { desc = "Reset git hunk" })
      map("n", "<leader>gn", function()
          require("gitsigns").nav_hunk("next")
      end, { desc = "Next git hunk" })
      map("n", "<leader>gN", function()
          require("gitsigns").nav_hunk("prev")
      end, { desc = "Previous git hunk" })

      -- Debugging
      map("n", "<leader>db", function()
          require("dap").toggle_breakpoint()
      end, { desc = "Toggle breakpoint" })
      map("n", "<leader>dc", function()
          require("dap").continue()
      end, { desc = "Debug continue/start" })
      map("n", "<leader>do", function()
          require("dap").step_over()
      end, { desc = "Debug step over" })
      map("n", "<leader>di", function()
          require("dap").step_into()
      end, { desc = "Debug step into" })
      map("n", "<leader>du", function()
          require("dapui").toggle()
      end, { desc = "Toggle debug UI" })

      -- Trouble
      map("n", "<leader>xx", "<cmd>Trouble diagnostics toggle<cr>", { desc = "Workspace diagnostics" })
      map("n", "<leader>xd", "<cmd>Trouble diagnostics toggle filter.buf=0<cr>", { desc = "Buffer diagnostics" })
      map("n", "<leader>xl", "<cmd>Trouble loclist toggle<cr>", { desc = "Location list" })
      map("n", "<leader>xq", "<cmd>Trouble qflist toggle<cr>", { desc = "Quickfix list" })

      -- Harpoon
      map("n", "<leader>ha", function()
          require("harpoon"):list():add()
      end, { desc = "Add file to harpoon" })
      map("n", "<leader>hh", function()
          local harpoon = require("harpoon")
          harpoon.ui:toggle_quick_menu(harpoon:list())
      end, { desc = "Toggle harpoon" })
      for index = 1, 4 do
          map("n", "<leader>h" .. index, function()
              require("harpoon"):list():select(index)
          end, { desc = "Harpoon " .. index })
      end

      -- Folding
      map("n", "zR", function()
          require("ufo").openAllFolds()
      end, { desc = "Open all folds" })
      map("n", "zM", function()
          require("ufo").closeAllFolds()
      end, { desc = "Close all folds" })
      map("n", "zr", function()
          require("ufo").openFoldsExceptKinds()
      end, { desc = "Open folds except kinds" })
      map("n", "zm", function()
          require("ufo").closeFoldsWith()
      end, { desc = "Close folds with count" })

      vim.api.nvim_create_autocmd("User", {
          pattern = "VeryLazy",
          callback = function()
              require("which-key").add({
                  { "<leader>c", group = "Code" },
                  { "<leader>d", group = "Debug" },
                  { "<leader>f", group = "Find/Files" },
                  { "<leader>g", group = "Git" },
                  { "<leader>h", group = "Harpoon" },
                  { "<leader>l", group = "LSP" },
                  { "<leader>x", group = "Diagnostics" },
              })
          end,
      })

      vim.opt.clipboard = "unnamedplus"
    '';
  };
}
